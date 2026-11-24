-- Meals on Wheels Helper — core schema, row-level security, volunteer actions, realtime.
--
-- Privacy model (from interviews: "volunteers should only have access to information
-- necessary to complete their assigned deliveries"):
--   * Coordinators can read and write everything.
--   * Volunteers see routes and the shift schedule (to swap / pick up shifts), but only
--     see recipients — and their instructions — on routes they are assigned to.
--   * Volunteers change shifts only through the security-definer functions below.

-- ---------------------------------------------------------------------------
-- Tables
-- ---------------------------------------------------------------------------

create table public.profiles (
  id                uuid primary key default gen_random_uuid(),
  user_id           uuid unique references auth.users (id) on delete set null,
  name              text not null,
  email             text not null unique,
  phone             text not null default '',
  role              text not null default 'volunteer' check (role in ('volunteer', 'coordinator')),
  availability      jsonb not null default '[]'::jsonb,
  availability_note text not null default '',
  created_at        timestamptz not null default now()
);

create table public.recipients (
  id                  uuid primary key default gen_random_uuid(),
  first_name          text not null,
  last_initial        text not null,
  address             text not null,
  unit                text,
  latitude            double precision not null,
  longitude           double precision not null,
  phone               text not null default '',
  emergency_contact   text not null default '',
  meal_type           text not null default 'With milk',
  meal_count          integer not null default 1,
  dietary_notes       text[] not null default '{}',
  accessibility_notes text[] not null default '{}',
  created_at          timestamptz not null default now()
);

create table public.instruction_notes (
  id            uuid primary key default gen_random_uuid(),
  recipient_id  uuid not null references public.recipients (id) on delete cascade,
  kind          text not null check (kind in ('entry', 'dropOff', 'communication', 'noAnswer')),
  text          text not null,
  status        text not null check (status in ('confirmed', 'pending', 'superseded')),
  source        text not null check (source in ('coordinator', 'volunteer', 'routeSheet', 'handwritten', 'aiDraft')),
  author        text not null,
  created_at    timestamptz,          -- null = undated (e.g. an old paper route sheet)
  confirmed_by  text,
  confirmed_at  timestamptz,
  original_text text                  -- raw voice/rough note an AI draft came from
);
create index on public.instruction_notes (recipient_id);

create table public.routes (
  id                uuid primary key default gen_random_uuid(),
  number            integer not null unique,
  area              text not null,
  stop_ids          uuid[] not null default '{}',   -- recipients, in delivery order
  estimated_minutes integer not null default 60
);

create table public.shifts (
  id            uuid primary key default gen_random_uuid(),
  route_id      uuid not null references public.routes (id) on delete cascade,
  date          timestamptz not null,               -- start of the delivery day
  volunteer_id  uuid references public.profiles (id) on delete set null,
  swap_request  jsonb,                              -- {reason, preferredDate, requestedAt}
  claimant_id   uuid references public.profiles (id) on delete set null,
  checked_in_at timestamptz,
  completed_at  timestamptz,
  feedback      jsonb,                              -- {rating, comment, submittedAt}
  unique (route_id, date)
);
create index on public.shifts (date);
create index on public.shifts (volunteer_id);

create table public.delivery_reports (
  id              uuid primary key default gen_random_uuid(),
  shift_id        uuid not null references public.shifts (id) on delete cascade,
  recipient_id    uuid not null references public.recipients (id) on delete cascade,
  volunteer_id    uuid references public.profiles (id) on delete set null,
  outcome         text not null check (outcome in ('handedToRecipient', 'leftAtDropOff', 'noAnswer', 'couldNotAccess', 'wellnessConcern', 'other')),
  note            text not null default '',
  timestamp       timestamptz not null default now(),
  needs_follow_up boolean not null default false,
  resolved_at     timestamptz,
  resolution      text
);
create index on public.delivery_reports (shift_id);
create index on public.delivery_reports (recipient_id);

-- ---------------------------------------------------------------------------
-- Helpers
-- ---------------------------------------------------------------------------

create function public.my_profile_id()
returns uuid language sql stable security definer set search_path = '' as $$
  select id from public.profiles where user_id = auth.uid()
$$;

create function public.is_coordinator()
returns boolean language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.profiles where user_id = auth.uid() and role = 'coordinator')
$$;

-- A volunteer can see a recipient if they're assigned to a current or upcoming shift on a route
-- that stops there.
create function public.can_see_recipient(rid uuid)
returns boolean language sql stable security definer set search_path = '' as $$
  select exists (
    select 1
    from public.shifts s
    join public.routes r on r.id = s.route_id
    where rid = any (r.stop_ids)
      and s.volunteer_id = public.my_profile_id()
      and s.date >= now() - interval '2 days'
  )
$$;

-- ---------------------------------------------------------------------------
-- Profiles: create on sign-up, protect role/identity fields
-- ---------------------------------------------------------------------------

create function public.handle_new_user()
returns trigger language plpgsql security definer set search_path = '' as $$
declare
  meta jsonb := coalesce(new.raw_user_meta_data, '{}'::jsonb);
begin
  -- A coordinator may have added this person already (e.g. a volunteer on the schedule):
  -- link that profile instead of creating a duplicate.
  update public.profiles set user_id = new.id
  where lower(email) = lower(new.email) and user_id is null;

  if not found then
    insert into public.profiles (user_id, name, email, phone, role, availability, availability_note)
    values (
      new.id,
      coalesce(nullif(meta ->> 'name', ''), split_part(new.email, '@', 1)),
      lower(new.email),
      coalesce(meta ->> 'phone', ''),
      case when meta ->> 'role' = 'coordinator' then 'coordinator' else 'volunteer' end,
      coalesce(meta -> 'availability', '[]'::jsonb),
      coalesce(meta ->> 'availability_note', '')
    );
  end if;
  return new;
end
$$;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

create function public.protect_profile_fields()
returns trigger language plpgsql security definer set search_path = '' as $$
begin
  if auth.uid() is not null
     and not public.is_coordinator()
     and (new.role is distinct from old.role
          or new.user_id is distinct from old.user_id
          or new.email is distinct from old.email) then
    raise exception 'Only a coordinator can change role, email or account link';
  end if;
  return new;
end
$$;

create trigger protect_profile_fields
  before update on public.profiles
  for each row execute function public.protect_profile_fields();

-- ---------------------------------------------------------------------------
-- Row-level security
-- ---------------------------------------------------------------------------

alter table public.profiles          enable row level security;
alter table public.recipients        enable row level security;
alter table public.instruction_notes enable row level security;
alter table public.routes            enable row level security;
alter table public.shifts            enable row level security;
alter table public.delivery_reports  enable row level security;

-- profiles
create policy "profiles: signed-in users can read" on public.profiles
  for select to authenticated using (true);
create policy "profiles: coordinators add" on public.profiles
  for insert to authenticated with check (public.is_coordinator());
create policy "profiles: edit own, coordinators edit any" on public.profiles
  for update to authenticated
  using (user_id = auth.uid() or public.is_coordinator())
  with check (user_id = auth.uid() or public.is_coordinator());
create policy "profiles: coordinators delete" on public.profiles
  for delete to authenticated using (public.is_coordinator());

-- recipients
create policy "recipients: coordinators, or volunteers on an assigned route" on public.recipients
  for select to authenticated using (public.is_coordinator() or public.can_see_recipient(id));
create policy "recipients: coordinators insert" on public.recipients
  for insert to authenticated with check (public.is_coordinator());
create policy "recipients: coordinators update" on public.recipients
  for update to authenticated using (public.is_coordinator()) with check (public.is_coordinator());
create policy "recipients: coordinators delete" on public.recipients
  for delete to authenticated using (public.is_coordinator());

-- instruction notes
create policy "notes: read with the recipient" on public.instruction_notes
  for select to authenticated using (public.is_coordinator() or public.can_see_recipient(recipient_id));
create policy "notes: coordinators add; volunteers suggest" on public.instruction_notes
  for insert to authenticated with check (
    public.is_coordinator()
    or (public.can_see_recipient(recipient_id) and status = 'pending' and source = 'volunteer')
  );
create policy "notes: coordinators update" on public.instruction_notes
  for update to authenticated using (public.is_coordinator()) with check (public.is_coordinator());
create policy "notes: coordinators delete" on public.instruction_notes
  for delete to authenticated using (public.is_coordinator());

-- routes
create policy "routes: signed-in users can read" on public.routes
  for select to authenticated using (true);
create policy "routes: coordinators insert" on public.routes
  for insert to authenticated with check (public.is_coordinator());
create policy "routes: coordinators update" on public.routes
  for update to authenticated using (public.is_coordinator()) with check (public.is_coordinator());
create policy "routes: coordinators delete" on public.routes
  for delete to authenticated using (public.is_coordinator());

-- shifts (volunteers change them through the functions below)
create policy "shifts: signed-in users can read" on public.shifts
  for select to authenticated using (true);
create policy "shifts: coordinators insert" on public.shifts
  for insert to authenticated with check (public.is_coordinator());
create policy "shifts: coordinators update" on public.shifts
  for update to authenticated using (public.is_coordinator()) with check (public.is_coordinator());
create policy "shifts: coordinators delete" on public.shifts
  for delete to authenticated using (public.is_coordinator());

-- delivery reports
create policy "reports: coordinators, or the volunteer who filed it" on public.delivery_reports
  for select to authenticated using (public.is_coordinator() or volunteer_id = public.my_profile_id());
create policy "reports: volunteers file for their own shifts" on public.delivery_reports
  for insert to authenticated with check (
    public.is_coordinator()
    or (volunteer_id = public.my_profile_id()
        and exists (select 1 from public.shifts s
                    where s.id = shift_id and s.volunteer_id = public.my_profile_id()))
  );
create policy "reports: coordinators update" on public.delivery_reports
  for update to authenticated using (public.is_coordinator()) with check (public.is_coordinator());
create policy "reports: coordinators delete" on public.delivery_reports
  for delete to authenticated using (public.is_coordinator());

-- ---------------------------------------------------------------------------
-- Volunteer shift actions
-- ---------------------------------------------------------------------------

create function public.check_in(shift_id uuid)
returns void language plpgsql security definer set search_path = '' as $$
begin
  update public.shifts set checked_in_at = now()
  where id = shift_id and volunteer_id = public.my_profile_id();
  if not found then raise exception 'Not your shift'; end if;
end
$$;

create function public.request_swap(shift_id uuid, reason text, preferred_date timestamptz default null)
returns void language plpgsql security definer set search_path = '' as $$
begin
  update public.shifts
  set swap_request = jsonb_build_object('reason', reason, 'preferredDate', preferred_date, 'requestedAt', now())
  where id = shift_id and volunteer_id = public.my_profile_id();
  if not found then raise exception 'Not your shift'; end if;
end
$$;

create function public.cancel_swap(shift_id uuid)
returns void language plpgsql security definer set search_path = '' as $$
begin
  update public.shifts set swap_request = null, claimant_id = null
  where id = shift_id and volunteer_id = public.my_profile_id();
  if not found then raise exception 'Not your shift'; end if;
end
$$;

create function public.claim_shift(shift_id uuid)
returns void language plpgsql security definer set search_path = '' as $$
declare
  me uuid := public.my_profile_id();
begin
  update public.shifts set claimant_id = me
  where id = shift_id
    and claimant_id is null
    and (volunteer_id is null or swap_request is not null)
    and volunteer_id is distinct from me
    and date >= date_trunc('day', now()) - interval '1 day';
  if not found then raise exception 'This shift is no longer open'; end if;
end
$$;

create function public.withdraw_claim(shift_id uuid)
returns void language plpgsql security definer set search_path = '' as $$
begin
  update public.shifts set claimant_id = null
  where id = shift_id and claimant_id = public.my_profile_id();
end
$$;

create function public.complete_shift(shift_id uuid, feedback jsonb default null)
returns void language plpgsql security definer set search_path = '' as $$
begin
  update public.shifts set completed_at = now(), feedback = complete_shift.feedback
  where id = shift_id and volunteer_id = public.my_profile_id();
  if not found then raise exception 'Not your shift'; end if;
end
$$;

-- ---------------------------------------------------------------------------
-- Grants & realtime
-- ---------------------------------------------------------------------------

grant usage on schema public to authenticated;
grant select, insert, update, delete on all tables in schema public to authenticated;
revoke all on all tables in schema public from anon;

revoke execute on all functions in schema public from public, anon;
grant execute on function
  public.my_profile_id(), public.is_coordinator(), public.can_see_recipient(uuid),
  public.check_in(uuid), public.request_swap(uuid, text, timestamptz), public.cancel_swap(uuid),
  public.claim_shift(uuid), public.withdraw_claim(uuid), public.complete_shift(uuid, jsonb)
to authenticated;

alter publication supabase_realtime add table
  public.profiles, public.recipients, public.instruction_notes,
  public.routes, public.shifts, public.delivery_reports;

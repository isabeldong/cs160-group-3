-- Accounts created before the schema existed never ran handle_new_user, so they have an
-- auth user but no profile (the app shows "Couldn't load your profile"). Give each one a
-- profile built from its sign-up metadata, the same way the trigger would have.

insert into public.profiles (user_id, name, email, phone, role, availability, availability_note)
select
  u.id,
  coalesce(nullif(u.raw_user_meta_data ->> 'name', ''), split_part(u.email, '@', 1)),
  lower(u.email),
  coalesce(u.raw_user_meta_data ->> 'phone', ''),
  case when u.raw_user_meta_data ->> 'role' = 'coordinator' then 'coordinator' else 'volunteer' end,
  coalesce(u.raw_user_meta_data -> 'availability', '[]'::jsonb),
  coalesce(u.raw_user_meta_data ->> 'availability_note', '')
from auth.users u
where u.email is not null
  and not exists (select 1 from public.profiles p where p.user_id = u.id)
on conflict (email) do update set user_id = excluded.user_id
  where public.profiles.user_id is null;

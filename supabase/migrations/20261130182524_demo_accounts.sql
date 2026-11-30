-- Demo sign-ins for the class demo (fictional people):
--   jordan@demo.org  (volunteer)    password: mealsdemo
--   dana@demo.org    (coordinator)  password: mealsdemo
-- Routes, recipients and shifts are loaded from the app (Coordinator → "Load demo data"),
-- so their dates are always relative to the day you load them.
-- Delete these users in Authentication → Users before using real data.

do $$
declare
  demo record;
  uid uuid;
begin
  for demo in
    select * from (values
      ('jordan@demo.org', '{"name": "Jordan Lee",  "phone": "(510) 555-0118", "role": "volunteer"}'::jsonb),
      ('dana@demo.org',   '{"name": "Dana Reyes",  "phone": "(510) 555-0142", "role": "coordinator"}'::jsonb)
    ) as t (email, meta)
  loop
    if not exists (select 1 from auth.users where email = demo.email) then
      uid := gen_random_uuid();

      insert into auth.users (
        instance_id, id, aud, role, email, encrypted_password, email_confirmed_at,
        raw_app_meta_data, raw_user_meta_data, created_at, updated_at,
        confirmation_token, email_change, email_change_token_new, recovery_token
      ) values (
        '00000000-0000-0000-0000-000000000000', uid, 'authenticated', 'authenticated', demo.email,
        extensions.crypt('mealsdemo', extensions.gen_salt('bf')), now(),
        '{"provider": "email", "providers": ["email"]}'::jsonb, demo.meta, now(), now(),
        '', '', '', ''
      );

      insert into auth.identities (id, user_id, provider_id, identity_data, provider, last_sign_in_at, created_at, updated_at)
      values (
        gen_random_uuid(), uid, uid::text,
        jsonb_build_object('sub', uid::text, 'email', demo.email, 'email_verified', true),
        'email', now(), now(), now()
      );
    end if;
  end loop;
end
$$;

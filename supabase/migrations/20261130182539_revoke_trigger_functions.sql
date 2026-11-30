-- Trigger functions aren't meant to be called through the API.
revoke execute on function public.handle_new_user(), public.protect_profile_fields() from authenticated, anon, public;

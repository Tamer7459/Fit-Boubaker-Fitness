-- Migration: Firebase Auth as identity provider (Third-Party Auth)
-- Run in Supabase SQL editor. Review before running in production.
--
-- Firebase JWTs have sub = Firebase UID (string), not a Supabase auth.users UUID.
-- Therefore device_tokens.user_id cannot reference auth.users and RLS must use
-- auth.jwt()->>'sub' (text) instead of auth.uid() (uuid).

begin;

-- device_tokens: drop FK to auth.users, change user_id to text
alter table public.device_tokens
  drop constraint if exists device_tokens_user_id_fkey;

alter table public.device_tokens
  alter column user_id type text using user_id::text;

-- RLS: compare JWT sub (Firebase UID / any provider subject) as text
drop policy if exists "authenticated own tokens" on public.device_tokens;
create policy "authenticated own tokens" on public.device_tokens
  for all to authenticated
  using ((auth.jwt()->>'sub') = user_id)
  with check ((auth.jwt()->>'sub') = user_id);

-- Optional but recommended: restrict JWTs to your Firebase project.
-- Replace placeholders before running:
--   <project-ref>         = your Supabase project ref (fsvcgjnnmivwrswdengk)
--   <firebase-project-id> = your Firebase project ID
--
-- create or replace function public.is_allowed_third_party_jwt()
-- returns bool
-- language sql
-- stable
-- returns null on null input
-- return (
--   (auth.jwt()->>'iss' = 'https://<project-ref>.supabase.co/auth/v1')
--   or (
--     auth.jwt()->>'iss' = 'https://securetoken.google.com/<firebase-project-id>'
--     and auth.jwt()->>'aud' = '<firebase-project-id>'
--   )
-- );
--
-- Then add a restrictive policy to each table/bucket/channel, e.g.:
-- create policy "Restrict to allowed JWT issuers"
--   on public.members
--   as restrictive
--   to authenticated
--   using ((select public.is_allowed_third_party_jwt()) is true);

commit;

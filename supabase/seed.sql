-- Optional sample data. Run after schema.sql.
-- Safe to re-run: uses fixed UUIDs with on conflict do nothing.

insert into public.members
  (id, first_name, last_name, phone, email, birth_date, gender, blood_type,
   height, weight, subscription_type, price, subscription_start,
   subscription_end, status, is_paid, subscription_history)
values
  ('11111111-1111-4111-8111-111111111111', 'Karim', 'Benali', '0550123456',
   'karim@example.com', current_date - interval '25 years', 'male', 'O+',
   178, 78.5, 'monthly', 3000, current_date - interval '10 days',
   current_date + interval '20 days', 'active', true,
   '[{"date":"2026-11-12T08:00:00Z","action":"payment","price":3000,"subscriptionType":"monthly"}]'::jsonb),
  ('22222222-2222-4222-8222-222222222222', 'Sofia', 'Mansouri', '0661234567',
   'sofia@example.com', current_date - interval '22 years', 'female', 'A+',
   165, 57.2, 'quarterly', 8000, current_date - interval '60 days',
   current_date + interval '30 days', 'active', true, '[]'::jsonb),
  ('33333333-3333-4333-8333-333333333333', 'Amine', 'Bouzid', '0772345678',
   null, current_date - interval '30 years', 'male', 'B+',
   182, 90.1, 'monthly', 3000, current_date - interval '40 days',
   current_date + interval '4 days', 'active', false, '[]'::jsonb),
  ('44444444-4444-4444-8444-444444444444', 'Nadia', 'Cherif', '0555987654',
   'nadia@example.com', current_date - interval '28 years', 'female', 'AB+',
   168, 61.0, 'yearly', 30000, current_date - interval '300 days',
   current_date - interval '65 days', 'expired', false, '[]'::jsonb),
  ('55555555-5555-4555-8555-555555555555', 'Yacine', 'Lalem', '0566123456',
   null, current_date - interval '19 years', 'male', 'A-',
   175, 70.0, 'monthly', 3000, current_date - interval '45 days',
   current_date + interval '15 days', 'active', false, '[]'::jsonb)
on conflict (id) do nothing;

insert into public.payments (id, member_id, amount, paid_at, method)
values
  ('a0000000-0000-4000-8000-000000000001', '11111111-1111-4111-8111-111111111111', 3000, now() - interval '2 days', 'cash'),
  ('a0000000-0000-4000-8000-000000000002', '22222222-2222-4222-8222-222222222222', 8000, now() - interval '5 days', 'transfer'),
  ('a0000000-0000-4000-8000-000000000003', '33333333-3333-4333-8333-333333333333', 3000, now() - interval '1 day', 'cash')
on conflict (id) do nothing;

insert into public.attendance (id, member_id, checked_at)
values
  ('b0000000-0000-4000-8000-000000000001', '11111111-1111-4111-8111-111111111111', now()),
  ('b0000000-0000-4000-8000-000000000002', '22222222-2222-4222-8222-222222222222', now() - interval '2 hours'),
  ('b0000000-0000-4000-8000-000000000003', '55555555-5555-4555-8555-555555555555', now() - interval '1 hour')
on conflict (id) do nothing;

insert into public.weight_entries (id, member_id, weight, recorded_at)
values
  ('c0000000-0000-4000-8000-000000000001', '11111111-1111-4111-8111-111111111111', 80.0, now() - interval '30 days'),
  ('c0000000-0000-4000-8000-000000000002', '11111111-1111-4111-8111-111111111111', 78.5, now() - interval '2 days'),
  ('c0000000-0000-4000-8000-000000000003', '33333333-3333-4333-8333-333333333333', 92.0, now() - interval '10 days'),
  ('c0000000-0000-4000-8000-000000000004', '33333333-3333-4333-8333-333333333333', 90.1, now())
on conflict (id) do nothing;

alter table public.rsvp_submissions
  add column if not exists event_key text;

update public.rsvp_submissions
set event_key = 'nashuha-shafiq-female'
where event_key is null or btrim(event_key) = '';

alter table public.rsvp_submissions
  alter column event_key set default 'nashuha-shafiq-female',
  alter column event_key set not null;

alter table public.rsvp_submissions
  drop constraint if exists rsvp_submissions_event_key_check;

alter table public.rsvp_submissions
  add constraint rsvp_submissions_event_key_check
  check (event_key in ('nashuha-shafiq-female', 'shafiq-nashuha-male'));

create index if not exists rsvp_submissions_event_key_created_at_idx
  on public.rsvp_submissions (event_key, created_at desc);

drop function if exists public.submit_rsvp_for_event(text, text, text, integer, text, text);

create function public.submit_rsvp_for_event(
  p_event_key text,
  p_name text,
  p_attendance text,
  p_pax integer,
  p_phone text default '',
  p_wish text default ''
)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_event_key text := btrim(coalesce(p_event_key, ''));
  v_name text := btrim(coalesce(p_name, ''));
  v_attendance text := btrim(coalesce(p_attendance, ''));
  v_phone text := btrim(coalesce(p_phone, ''));
  v_wish text := btrim(coalesce(p_wish, ''));
begin
  if v_event_key not in ('nashuha-shafiq-female', 'shafiq-nashuha-male') then
    raise exception 'RSVP event tidak sah.' using errcode = '22023';
  end if;

  if char_length(v_name) < 1 or char_length(v_name) > 80 then
    raise exception 'Nama mesti antara 1 hingga 80 aksara.' using errcode = '22023';
  end if;

  if v_attendance not in ('Hadir', 'Tidak Hadir', 'Mungkin') then
    raise exception 'Pilihan kehadiran tidak sah.' using errcode = '22023';
  end if;

  if p_pax is null or p_pax < 1 or p_pax > 10 then
    raise exception 'Jumlah pax mesti antara 1 hingga 10.' using errcode = '22023';
  end if;

  if char_length(v_phone) > 30 then
    raise exception 'No telefon mesti 30 aksara atau kurang.' using errcode = '22023';
  end if;

  if char_length(v_wish) > 240 then
    raise exception 'Ucapan mesti 240 aksara atau kurang.' using errcode = '22023';
  end if;

  insert into public.rsvp_submissions (
    event_key,
    name,
    attendance,
    pax,
    phone,
    wish,
    source
  )
  values (
    v_event_key,
    v_name,
    v_attendance,
    p_pax,
    v_phone,
    v_wish,
    'Supabase RSVP API - ' || v_event_key
  );
end;
$$;

create or replace function public.submit_rsvp(
  p_name text,
  p_attendance text,
  p_pax integer,
  p_phone text default '',
  p_wish text default ''
)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  perform public.submit_rsvp_for_event(
    'nashuha-shafiq-female',
    p_name,
    p_attendance,
    p_pax,
    p_phone,
    p_wish
  );
end;
$$;

drop function if exists public.list_public_rsvps_for_event(text, integer);

create function public.list_public_rsvps_for_event(
  p_event_key text,
  p_limit integer default 20
)
returns table (
  created_at timestamptz,
  name text,
  attendance text,
  pax integer,
  wish text,
  source text
)
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_event_key text := btrim(coalesce(p_event_key, ''));
begin
  if v_event_key not in ('nashuha-shafiq-female', 'shafiq-nashuha-male') then
    raise exception 'RSVP event tidak sah.' using errcode = '22023';
  end if;

  return query
  select
    submission.created_at,
    submission.name,
    submission.attendance,
    submission.pax::integer,
    submission.wish,
    submission.source
  from public.rsvp_submissions as submission
  where submission.event_key = v_event_key
  order by submission.created_at desc
  limit least(greatest(coalesce(p_limit, 20), 1), 20);
end;
$$;

create or replace function public.list_public_rsvps(p_limit integer default 20)
returns table (
  created_at timestamptz,
  name text,
  attendance text,
  pax integer,
  wish text,
  source text
)
language sql
stable
security definer
set search_path = ''
as $$
  select *
  from public.list_public_rsvps_for_event('nashuha-shafiq-female', p_limit);
$$;

revoke all on function public.submit_rsvp(text, text, integer, text, text) from public;
revoke all on function public.submit_rsvp_for_event(text, text, text, integer, text, text) from public;
revoke all on function public.list_public_rsvps(integer) from public;
revoke all on function public.list_public_rsvps_for_event(text, integer) from public;

grant execute on function public.submit_rsvp(text, text, integer, text, text) to anon, authenticated;
grant execute on function public.submit_rsvp_for_event(text, text, text, integer, text, text) to anon, authenticated;
grant execute on function public.list_public_rsvps(integer) to anon, authenticated;
grant execute on function public.list_public_rsvps_for_event(text, integer) to anon, authenticated;

comment on column public.rsvp_submissions.event_key is
  'Separates RSVP streams that share the same Supabase project and table.';

comment on table public.rsvp_submissions is
  'Durable RSVP responses for the Nashuha Shafiq wedding invitations, separated by event_key.';

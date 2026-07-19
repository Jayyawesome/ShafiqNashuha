revoke all on table public.rsvp_submissions from anon, authenticated;

drop policy if exists rsvp_public_insert on public.rsvp_submissions;
drop policy if exists rsvp_public_read on public.rsvp_submissions;

drop function if exists public.submit_rsvp(text, text, integer, text, text);

create function public.submit_rsvp(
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
  v_name text := btrim(coalesce(p_name, ''));
  v_attendance text := btrim(coalesce(p_attendance, ''));
  v_phone text := btrim(coalesce(p_phone, ''));
  v_wish text := btrim(coalesce(p_wish, ''));
begin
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
    name,
    attendance,
    pax,
    phone,
    wish,
    source
  )
  values (
    v_name,
    v_attendance,
    p_pax,
    v_phone,
    v_wish,
    'Supabase RSVP API'
  );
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
  select
    submission.created_at,
    submission.name,
    submission.attendance,
    submission.pax::integer,
    submission.wish,
    submission.source
  from public.rsvp_submissions as submission
  order by submission.created_at desc
  limit least(greatest(coalesce(p_limit, 20), 1), 20);
$$;

revoke all on function public.submit_rsvp(text, text, integer, text, text) from public;
revoke all on function public.list_public_rsvps(integer) from public;

grant execute on function public.submit_rsvp(text, text, integer, text, text) to anon, authenticated;
grant execute on function public.list_public_rsvps(integer) to anon, authenticated;

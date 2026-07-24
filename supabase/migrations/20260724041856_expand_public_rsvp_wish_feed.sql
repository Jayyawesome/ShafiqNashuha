create or replace function public.list_public_rsvps_for_event(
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
  limit least(greatest(coalesce(p_limit, 20), 1), 200);
end;
$$;

revoke all on function public.list_public_rsvps_for_event(text, integer) from public;
grant execute on function public.list_public_rsvps_for_event(text, integer) to anon, authenticated;

comment on function public.list_public_rsvps_for_event(text, integer) is
  'Returns a bounded public RSVP feed for one wedding invitation side.';

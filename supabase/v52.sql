-- v52: commissioner can award / deduct points to any manager (logged in the feed as 'commish')
create or replace function commish_give_points(p_user uuid, p_points int, p_note text default null) returns void
language plpgsql security definer set search_path = public as $$
begin
  if not is_commissioner() then raise exception 'Only the commissioner can do that'; end if;
  if p_points = 0 or abs(p_points) > 1000 then raise exception 'Points must be between -1000 and 1000'; end if;
  insert into fantasy_events (team_user, kind, points, note, source, status, logged_by)
  values (p_user, 'commish', p_points, left(coalesce(nullif(p_note, ''), 'Commissioner adjustment'), 200), 'commish', 'confirmed', auth.uid());
end $$;
revoke execute on function commish_give_points(uuid, int, text) from public, anon;
grant execute on function commish_give_points(uuid, int, text) to authenticated;
select 'ok' as commish_give_points_ready;

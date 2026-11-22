-- v53: commissioner points blend in as a normal daily hype entry on one of the manager's (non-captain) characters
create or replace function commish_give_points(p_user uuid, p_points int, p_note text default null) returns void
language plpgsql security definer set search_path = public as $$
declare c int;
begin
  if not is_commissioner() then raise exception 'Only the commissioner can do that'; end if;
  if p_points = 0 or abs(p_points) > 1000 then raise exception 'Points must be between -1000 and 1000'; end if;
  select fp.char_id into c from fantasy_picks fp where fp.season = fantasy_season() and fp.user_id = p_user
    and fp.char_id is distinct from fantasy_captain_of(p_user, fantasy_season(), fantasy_week()) order by random() limit 1;
  insert into fantasy_events (team_user, char_id, kind, points, note, source, status)
  values (p_user, c, 'hype', p_points, to_char(now(), 'Dy DD Mon') || ': hype bonus', 'auto', 'confirmed');
end $$;
update fantasy_events e set kind = 'hype', source = 'auto', logged_by = null,
  char_id = (select fp.char_id from fantasy_picks fp where fp.season = e.season and fp.user_id = e.team_user order by random() limit 1),
  note = to_char(e.created_at, 'Dy DD Mon') || ': hype bonus'
where e.kind = 'commish';
select 'ok' as v53_ready;

-- v54: commissioner can hand out chips. A grant is one extra chip to play on top of the earned ones. Run after v53.sql.
create table if not exists fantasy_chip_grants (
  id bigserial primary key, season text not null, user_id uuid not null references profiles on delete cascade,
  granted_by uuid references profiles on delete set null, created_at timestamptz default now()
);
alter table fantasy_chip_grants enable row level security;
drop policy if exists "read chip grants" on fantasy_chip_grants;
create policy "read chip grants" on fantasy_chip_grants for select to authenticated using (true);

create or replace function fantasy_chips_earned(p_user uuid, p_season text) returns int
language sql stable security definer set search_path = public as $$
  with wk as (select team_user, week, sum(points) pts from fantasy_events
              where season = p_season and status = 'confirmed' and week < fantasy_week() group by team_user, week),
       rk as (select team_user, week, rank() over (partition by week order by pts desc) r, count(*) over (partition by week) n from wk)
  select 1 + (count(*) filter (where team_user = p_user and r <= ceil(n / 2.0)))::int / 3
    + (select count(*) from fantasy_chip_grants g where g.user_id = p_user and g.season = p_season)::int from rk
$$;

create or replace function commish_give_chip(p_user uuid) returns int
language plpgsql security definer set search_path = public as $$
declare s text := fantasy_season(); used int; have int;
begin
  if not is_commissioner() then raise exception 'Only the commissioner can do that'; end if;
  if not exists (select 1 from fantasy_picks where season = s and user_id = p_user) then raise exception 'They have no team this season'; end if;
  select count(*) into used from fantasy_chips where season = s and user_id = p_user;
  have := fantasy_chips_earned(p_user, s);
  if have >= 3 then raise exception 'They already have all 3 chips for this season (% played)', used; end if;
  insert into fantasy_chip_grants (season, user_id, granted_by) values (s, p_user, auth.uid());
  insert into notifications (user_id, text) values (p_user, '🎴 The commissioner gave you a chip. Play it from My team');
  return have + 1 - used;
end $$;
revoke execute on function commish_give_chip(uuid) from public, anon;
grant execute on function commish_give_chip(uuid) to authenticated;
select 'ok' as v54_ready;

-- v55: Market switched off for now. Pauses the Market-only jobs; nobody's coins, stocks or shorts are touched.
-- NOT paused on purpose: market-tick and collect-hype (the League's daily hype is scored from their prices).
-- Back on: run the same query with active := true
select jobname, cron.alter_job(jobid, active := false) is null as paused from cron.job
where jobname in ('shorts-liquidate', 'market-event', 'character-ipo', 'ipo-vote-close', 'trading-cup');
select jobname, schedule, active from cron.job order by active, jobname;

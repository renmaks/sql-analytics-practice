-- Рассмотрим «месяц подписки» как месяц из date_trunc(’month’, started_at).
-- Нужно оценить retention пользователей.
-- Шаг 1. Для каждого пользователя и месяца подписки start_month посчитайте,
-- сколько последующих месяцев (start_month + n) у этого пользователя была хотя бы одна активная подписка (любая).
-- Шаг 2. Для каждого start_month посчитайте:
-- • cohort_size — количество уникальных пользователей, начавших в этом месяце;
-- • avg_active_months — среднее число месяцев, в течение которых они оставались подписанными (по метрике из шага 1).
with cohorts as (
    select distinct
        s.user_id,
        date_trunc('month', s.started_at)::date as start_month
    from subscriptions s
    where s.started_at < date_trunc('month', current_date) + interval '1 month'
),
active_months as (
    select distinct
        s.user_id,
        months.active_month::date as active_month
    from sf.subscriptions s
    cross join lateral generate_series(
        date_trunc('month', s.started_at),
        least(
            date_trunc('month', current_date),
            date_trunc(
                'month',
                coalesce(
                    s.cancelled_at - interval '1 microsecond',
                    current_timestamp::timestamp
                )
            )
        ),
        interval '1 month'
    ) as months(active_month)
    where (s.cancelled_at is null or s.cancelled_at > s.started_at)
),
user_cohort_stats as (
    select
        c.start_month,
        c.user_id,
        count(a.active_month) as active_months
    from cohorts c
    left join active_months a on a.user_id = c.user_id
       and a.active_month >= c.start_month
    group by
        c.start_month,
        c.user_id
)
select
    start_month,
    count(*) as cohort_size,
    round(avg(active_months), 2) as avg_active_months
from user_cohort_stats
group by start_month
order by start_month;
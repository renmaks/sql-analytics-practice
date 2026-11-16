-- Для каждого дня и каждой страны нужно посчитать:
-- daily_revenue — дневную выручку: сумма amount по оплатам (не возвратам), где
-- paid_at::date равен этому дню;
-- rolling_7d_revenue — скользящую 7-дневную выручку: сумма daily_revenue за текущий день и предыдущие 6 дней.
-- Результат:
-- revenue_date
-- country_code
-- daily_revenue
-- rolling_7d_revenue
-- Использовать оконную функцию с PARTITION BY country_code ORDER BY revenue_date и
-- явным ROWS BETWEEN 6 PRECEDING AND CURRENT ROW.
-- В daily_revenue учитывать только успешные оплаты: is_refund = false и amount > 0.
-- Учтите, что в какие-то дни платежей может не быть: подумайте, как добить календарь до
-- полного набора дней (например, через CTE и generate_series), чтобы окно шло по дням
-- без пропусков.
with daily as (
    select
        p.paid_at::date as revenue_date,
        u.country_code,
        sum(p.amount) as daily_revenue
    from sf.payments p
    left join sf.subscriptions s on s.subscription_id = p.subscription_id
    left join sf.users u on s.user_id = u.user_id
    where 1=1
        and p.is_refund = false
        and p.amount > 0
    group by
        p.paid_at::date,
        u.country_code
),
all_dates as (
    select generate_series(
        min(revenue_date),
        max(revenue_date),
        '1 day'::interval
    )::date as revenue_date
    from daily
),
countries as (
    select distinct country_code
    from daily
),
calendar as (
    select
        d.revenue_date,
        c.country_code
    from all_dates d
    cross join countries c
)
select
    с.revenue_date,
    с.country_code,
    coalesce(d.daily_revenue, 0) as daily_revenue,
    sum(coalesce(d.daily_revenue, 0)) over (
        partition by с.country_code
        order by с.revenue_date
        rows between 6 preceding and current row
    ) as rolling_7d_revenue
from calendar с
left join daily d on с.revenue_date = d.revenue_date
    and с.country_code is not distinct from d.country_code
order by
    с.revenue_date,
    daily_revenue desc;

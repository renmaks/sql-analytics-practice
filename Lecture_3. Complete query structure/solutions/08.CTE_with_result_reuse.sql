-- Нужно:
-- В CTE user_stats посчитать по каждому пользователю:
-- – total_minutes — суммарное время просмотра;
-- – paid_revenue — сумму всех положительных платежей (amount > 0) по успешным оплатам (is_refund = false);
-- – active_subscriptions — количество активных подписок (cancelled_at IS NULL).
-- Используя этот CTE дважды:
-- – (а) вывести топ-10 пользователей по total_minutes;
-- – (б) вывести топ-10 пользователей по paid_revenue.
-- Решение должно использовать один и тот же CTE user_stats в обеих выборках
-- (например, через UNION ALL двух запросов, которые опираются на один CTE).
-- Формат можно выбрать самостоятельно. Например:
-- • metric_type — ’minutes’ или ’revenue’
-- • user_id
-- • full_name
-- • metric_value
-- • rank_in_metric
with user_stats as (
    select
        u.user_id,
        u.full_name,
        coalesce(v.total_minutes, 0) as total_minutes,
        coalesce(p.paid_revenue, 0) as paid_revenue,
        coalesce(s.active_subscriptions, 0) as active_subscriptions
    from sf.users as u
    left join (
        select
            user_id,
            sum(minutes_watched) as total_minutes
        from sf.viewings
        group by user_id
    ) v on v.user_id = u.user_id
    left join (
        select
            s.user_id,
            sum(p.amount) as paid_revenue
        from sf.payments p
        join sf.subscriptions s on s.subscription_id = p.subscription_id
        where 1=1
            and p.amount > 0
            and p.is_refund = false
        group by s.user_id
    ) p on p.user_id = u.user_id
    left join (
        select
            s.user_id,
            count(*) as active_subscriptions
        from sf.subscriptions s
        where s.cancelled_at is null
        group by user_id
    ) s on s.user_id = u.user_id
)

(
    select
        'minutes' as metric_type,
        user_id,
        full_name,
        total_minutes::numeric as metric_value,
        row_number() over (
            order by total_minutes desc, user_id
        ) as rank_in_metric
    from user_stats
    order by total_minutes desc, user_id
    limit 10
)

union all

(
    select
        'revenue' as metric_type,
        user_id,
        full_name,
        paid_revenue::numeric as metric_value,
        row_number() over (
            order by paid_revenue desc, user_id
        ) as rank_in_metric
    from user_stats
    order by paid_revenue desc, user_id
    limit 10
)

order by metric_type, rank_in_metric;
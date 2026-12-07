-- Создайте представление sf.active_premium_subscriptions со столбцами:
-- • subscription_id
-- • user_id
-- • plan_id
-- • started_at
-- • cancelled_at
-- • monthly_price
-- для подписок, удовлетворяющих условиям:
-- • подписка не отменена: cancelled_at IS NULL;
-- • план активен: is_active = true;
-- • план премиальный: is_premium = true.
-- • Представление должно быть изменяемым (через него можно делать INSERT/UPDATE/DELETE в базовую таблицу).
-- • Добавьте WITH CHECK OPTION так, чтобы через это представление нельзя было:
-- – вставить подписку на непремиальный или неактивный план;
-- – изменить строку так, чтобы cancelled_at перестал быть NULL.
create or replace view sf.active_premium_subscriptions as
select
    s.subscription_id,
    s.user_id,
    s.plan_id,
    s.started_at,
    s.cancelled_at,
    (
        select p.monthly_price
        from sf.plans as p
        where p.plan_id = s.plan_id
    ) as monthly_price
from sf.subscriptions as s
where 1=1
    and s.cancelled_at is null
    and exists (
        select 1
        from sf.plans as p
        where 1=1
            and p.plan_id = s.plan_id
            and p.is_active = true
            and p.is_premium = true
    )
with check option;

select *
from sf.active_premium_subscriptions
order by started_at desc
limit 5;
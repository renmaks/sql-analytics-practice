-- Для каждого пользователя и типа устройства (device_type) нужно:
-- посчитать суммарное время просмотра total_minutes (сумма minutes_watched);
-- посчитать количество разных шоу distinct_shows (число уникальных show_id).
-- Затем для каждого пользователя вывести только топ-2 устройства по total_minutes.
-- Нужно вывести поля:
-- user_id
-- device_type
-- total_minutes
-- distinct_shows
-- device_rank_for_user — ранг устройства внутри пользователя (1 или 2)
-- Запрещено делать DISTINCT по всему результату: агрегаты должны считаться корректно по исходным событиям просмотров
-- Используйте оконные функции для ранжирования устройств по пользователю.
select *
from
    (
    select
        v.user_id,
        v.device_type,
        sum(v.minutes_watched)    as total_minutes,
        count(distinct v.show_id) as distinct_shows,
        dense_rank() over
            (partition by v.user_id
            order by sum(v.minutes_watched) desc
            )                     as device_rank_for_user
    from sf.viewings v
    group by
        v.user_id,
        v.device_type
    ) as v2
where v2.device_rank_for_user <= 2
order by
    v2.user_id,
    v2.total_minutes desc;
-- Для заданного «корневого» пользователя (например, root_user_id = 42)
-- нужно построить дерево всех рефералов: прямых и непрямых.
-- Выведите:
-- • user_id
-- • full_name
-- • level
-- • path
-- где:
-- • level — 0 для корня, 1 для тех, кого пригласил корень, 2 — кого пригласили они, и т.д.
-- • path — строка
-- Используйте WITH RECURSIVE.
-- Предусмотрите защиту от потенциальных циклов:
--  либо ограничьте глубину, например level <= 10 ;
--  либо добавьте проверку, что текущий user_id ещё не встречался в path (подойдёт любой корректный способ)
with recursive referral_tree as (
    select
        u.user_id,
        u.full_name,
        0 as level,
        u.user_id::text as path,
        array[u.user_id] as visited_ids,
        array[u.user_id] as sort_path
    from sf.users u

    union all

    select
        child.user_id,
        child.full_name,
        parent.level + 1,
        parent.path || ' > ' || child.user_id::text,
        parent.visited_ids || child.user_id,
        parent.sort_path || child.user_id
    from referral_tree as parent
    join sf.users child on child.referrer_user_id = parent.user_id
    where not (child.user_id = any(parent.visited_ids))
)
select
    user_id,
    full_name,
    level,
    path
from referral_tree
order by sort_path;


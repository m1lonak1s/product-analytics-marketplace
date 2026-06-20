-- Проверки качества событийных данных

-- 1. Дубли событий
SELECT
    user_id,
    listing_id,
    event_name,
    event_time,
    COUNT(*) AS duplicates
FROM listing_events
GROUP BY user_id, listing_id, event_name, event_time
HAVING COUNT(*) > 1;

-- 2. Пропуски в ключевых полях
SELECT
    SUM(CASE WHEN user_id IS NULL THEN 1 ELSE 0 END) AS missing_user_id,
    SUM(CASE WHEN listing_id IS NULL THEN 1 ELSE 0 END) AS missing_listing_id,
    SUM(CASE WHEN event_time IS NULL THEN 1 ELSE 0 END) AS missing_event_time,
    SUM(CASE WHEN event_name IS NULL THEN 1 ELSE 0 END) AS missing_event_name
FROM listing_events;

-- 3. Некорректный порядок событий в воронке
WITH t AS (
    SELECT
        listing_id,
        MIN(CASE WHEN event_name = 'open_form' THEN event_time END) AS open_form_time,
        MIN(CASE WHEN event_name = 'add_photo' THEN event_time END) AS add_photo_time,
        MIN(CASE WHEN event_name = 'fill_description' THEN event_time END) AS description_time,
        MIN(CASE WHEN event_name = 'set_price' THEN event_time END) AS price_time,
        MIN(CASE WHEN event_name = 'publish' THEN event_time END) AS publish_time
    FROM listing_events
    GROUP BY listing_id
)
SELECT *
FROM t
WHERE
    add_photo_time < open_form_time
    OR description_time < add_photo_time
    OR price_time < description_time
    OR publish_time < price_time;
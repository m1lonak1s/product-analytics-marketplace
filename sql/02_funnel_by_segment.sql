-- Воронка по сегментам: платформа, категория, новый/старый пользователь
WITH listing_level AS (
    SELECT
        listing_id,
        platform,
        category,
        is_new_user,
        MAX(CASE WHEN event_name = 'open_form' THEN 1 ELSE 0 END) AS open_form,
        MAX(CASE WHEN event_name = 'add_photo' THEN 1 ELSE 0 END) AS add_photo,
        MAX(CASE WHEN event_name = 'fill_description' THEN 1 ELSE 0 END) AS fill_description,
        MAX(CASE WHEN event_name = 'set_price' THEN 1 ELSE 0 END) AS set_price,
        MAX(CASE WHEN event_name = 'publish' THEN 1 ELSE 0 END) AS publish
    FROM listing_events
    GROUP BY listing_id, platform, category, is_new_user
)
SELECT
    platform,
    category,
    is_new_user,
    COUNT(*) AS started_listings,
    ROUND(100.0 * SUM(add_photo) / COUNT(*), 2) AS cr_open_to_photo,
    ROUND(100.0 * SUM(fill_description) / NULLIF(SUM(add_photo), 0), 2) AS cr_photo_to_description,
    ROUND(100.0 * SUM(publish) / COUNT(*), 2) AS cr_total_to_publish
FROM listing_level
GROUP BY platform, category, is_new_user
ORDER BY cr_total_to_publish ASC;
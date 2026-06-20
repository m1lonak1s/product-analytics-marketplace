-- Воронка публикации объявления
WITH funnel AS (
    SELECT
        listing_id,
        MAX(CASE WHEN event_name = 'open_form' THEN 1 ELSE 0 END) AS open_form,
        MAX(CASE WHEN event_name = 'add_photo' THEN 1 ELSE 0 END) AS add_photo,
        MAX(CASE WHEN event_name = 'fill_description' THEN 1 ELSE 0 END) AS fill_description,
        MAX(CASE WHEN event_name = 'set_price' THEN 1 ELSE 0 END) AS set_price,
        MAX(CASE WHEN event_name = 'publish' THEN 1 ELSE 0 END) AS publish
    FROM listing_events
    GROUP BY listing_id
)
SELECT
    COUNT(*) AS started_listings,
    SUM(add_photo) AS add_photo,
    ROUND(100.0 * SUM(add_photo) / COUNT(*), 2) AS cr_open_to_photo,
    SUM(fill_description) AS fill_description,
    ROUND(100.0 * SUM(fill_description) / NULLIF(SUM(add_photo), 0), 2) AS cr_photo_to_description,
    SUM(set_price) AS set_price,
    ROUND(100.0 * SUM(set_price) / NULLIF(SUM(fill_description), 0), 2) AS cr_description_to_price,
    SUM(publish) AS published,
    ROUND(100.0 * SUM(publish) / NULLIF(SUM(set_price), 0), 2) AS cr_price_to_publish,
    ROUND(100.0 * SUM(publish) / COUNT(*), 2) AS cr_total
FROM funnel;
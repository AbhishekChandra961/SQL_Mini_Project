-- ==============================================================
-- Q8. Busiest Posting Hours or Days
-- ==============================================================
-- Objective : Find which hour/day sees most posting activity.
-- Tables    : posts
-- --------------------------------------------------------------
USE Social_Media;

-- Busiest hour of the day
SELECT  HOUR(created_at) AS post_hour,
        COUNT(*)         AS total_posts
FROM posts
GROUP BY post_hour
ORDER BY total_posts DESC;

-- Busiest weekday
SELECT  DAYNAME(created_at) AS day_name,
        COUNT(*)            AS total_posts
FROM posts
GROUP BY day_name
ORDER BY total_posts DESC;

-- Approach:
--   Extract HOUR() / DAYNAME() from created_at and count posts per bucket.

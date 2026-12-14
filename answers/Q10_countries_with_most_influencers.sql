-- ==============================================================
-- Q10. Top Countries with Most Influencers
-- ==============================================================
-- Objective : Identify countries with the highest number of influencers.
-- Tables    : users, followers
-- --------------------------------------------------------------
USE Social_Media;

SELECT *
FROM (
    SELECT  u.country,
            u.user_id,
            u.username,
            COUNT(f.follower_user_id) AS follower_count,
            DENSE_RANK() OVER (ORDER BY COUNT(f.follower_user_id) DESC) AS rnk
    FROM users AS u
    JOIN followers AS f
        ON u.user_id = f.user_id
    GROUP BY u.country, u.user_id, u.username
) AS ranked
WHERE rnk = 1;

-- Approach:
--   Count followers per user, rank users with DENSE_RANK() (ties share a
--   rank), and keep rank 1 - i.e. the most-followed user(s) and their country.
--   Requires MySQL 8.0+ for window functions.

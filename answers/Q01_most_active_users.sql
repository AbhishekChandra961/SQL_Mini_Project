-- ==============================================================
-- Q1. Most Active Users (Posts + Comments)
-- ==============================================================
-- Objective : Find top 10 users based on combined number of posts and comments.
-- Tables    : users, posts, comments
-- --------------------------------------------------------------
USE Social_Media;

SELECT  u.user_id,
        u.username,
        COALESCE((post_count + comment_count), 0) AS total_activity,
        COALESCE(post_count, 0)                   AS total_post,
        COALESCE(comment_count, 0)                AS total_comment
FROM users AS u
LEFT JOIN (
    SELECT user_id, COUNT(*) AS post_count
    FROM posts
    GROUP BY user_id) AS p
    ON u.user_id = p.user_id
LEFT JOIN (
    SELECT user_id, COUNT(*) AS comment_count
    FROM comments
    GROUP BY user_id) AS c
    ON u.user_id = c.user_id
ORDER BY total_activity DESC
LIMIT 10;

-- Approach:
--   Aggregate posts and comments per user in separate derived tables, then
--   LEFT JOIN both onto users and rank by post_count + comment_count.
--   Aggregating before joining avoids the row multiplication you would get
--   from joining posts and comments directly.

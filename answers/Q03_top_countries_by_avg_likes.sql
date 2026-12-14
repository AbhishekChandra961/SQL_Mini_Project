-- ==============================================================
-- Q3. Top Countries by Average Engagement
-- ==============================================================
-- Objective : Find countries with the highest average likes per post.
-- Tables    : posts, likes, users
-- --------------------------------------------------------------
USE Social_Media;

SELECT  u.country,
        AVG(post_likes.like_per_post) AS average_likes_per_post
FROM (
    SELECT p.post_id, p.user_id, COUNT(l.like_id) AS like_per_post
    FROM posts AS p
    LEFT JOIN likes AS l
        ON p.post_id = l.post_id          -- likes received BY THE POST
    GROUP BY p.post_id, p.user_id) AS post_likes
JOIN users AS u
    ON post_likes.user_id = u.user_id
GROUP BY u.country
ORDER BY average_likes_per_post DESC;

-- Approach:
--   Step 1: likes per post.  Step 2: attach the post author's country.
--   Step 3: average the per-post like counts by country.
--
-- NOTE (correction vs. original submission):
--   The original file joined posts to likes on p.user_id = l.user_id, which
--   counts likes the AUTHOR GAVE rather than likes the POST RECEIVED.
--   The join condition is corrected to p.post_id = l.post_id here.
--   The untouched original is still in "Social Media - Question.sql".

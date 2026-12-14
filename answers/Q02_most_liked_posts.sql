-- ==============================================================
-- Q2. Most Liked Posts and Creators
-- ==============================================================
-- Objective : Identify posts with maximum likes along with their creator.
-- Tables    : posts, users, likes
-- --------------------------------------------------------------
USE Social_Media;

SELECT  u.user_id,
        u.username,
        p.post_id,
        p.content,
        COUNT(l.like_id) AS total_likes
FROM posts AS p
JOIN users AS u
    ON p.user_id = u.user_id
LEFT JOIN likes AS l
    ON p.post_id = l.post_id
GROUP BY u.user_id, u.username, p.post_id, p.content
ORDER BY total_likes DESC
LIMIT 10;

-- Approach:
--   posts + users (creator) + likes. LEFT JOIN on likes keeps posts that
--   have zero likes; COUNT(l.like_id) counts only real likes (not NULLs).

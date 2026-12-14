-- ==============================================================
-- Q6. Followers Who Never Interacted
-- ==============================================================
-- Objective : Identify users who follow others but have never liked or commented.
-- Tables    : users, followers, likes, comments
-- --------------------------------------------------------------
USE Social_Media;

SELECT  u.user_id,
        u.username
FROM users AS u
WHERE EXISTS (
        SELECT 1
        FROM followers AS f
        WHERE f.follower_user_id = u.user_id)   -- follows someone
  AND NOT EXISTS (
        SELECT 1
        FROM likes AS l
        WHERE l.user_id = u.user_id)            -- never liked
  AND NOT EXISTS (
        SELECT 1
        FROM comments AS c
        WHERE c.user_id = u.user_id);           -- never commented

-- Approach:
--   Correlated EXISTS / NOT EXISTS. These stop at the first matching row and
--   are NULL-safe, unlike NOT IN.

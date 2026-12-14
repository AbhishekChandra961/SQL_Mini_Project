-- ==============================================================
-- Q9. Inactive Users
-- ==============================================================
-- Objective : Find users who have never posted, liked, or commented.
-- Tables    : users, posts, likes, comments
-- --------------------------------------------------------------
USE Social_Media;

SELECT  u.user_id,
        u.username
FROM users AS u
WHERE NOT EXISTS (SELECT 1 FROM posts    AS p WHERE p.user_id = u.user_id)
  AND NOT EXISTS (SELECT 1 FROM likes    AS l WHERE l.user_id = u.user_id)
  AND NOT EXISTS (SELECT 1 FROM comments AS c WHERE c.user_id = u.user_id);

-- Approach:
--   An anti-join: keep a user only if no row exists for them in any of the
--   three activity tables.

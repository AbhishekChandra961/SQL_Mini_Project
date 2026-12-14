-- ==============================================================
-- Q5. Top Influencers (Users with Most Followers)
-- ==============================================================
-- Objective : List users with the highest follower count.
-- Tables    : users, followers
-- --------------------------------------------------------------
USE Social_Media;

-- Option A - subquery.  Compact, but returns the user only (no count).
SELECT user_id, username
FROM users
WHERE user_id = (
    SELECT user_id
    FROM followers
    GROUP BY user_id
    ORDER BY COUNT(follower_user_id) DESC
    LIMIT 1);

-- Option B - join.  Preferred: also returns the follower count.
SELECT  u.user_id,
        u.username,
        COUNT(f.follower_user_id) AS followerCount
FROM users AS u
JOIN followers AS f
    ON u.user_id = f.user_id
GROUP BY u.user_id, u.username
ORDER BY followerCount DESC
LIMIT 1;

-- Approach:
--   In `followers`, user_id is the person being followed and
--   follower_user_id is the follower, so counting follower_user_id per
--   user_id gives each user's follower count.
--   Change LIMIT 1 to LIMIT 10 for a leaderboard.

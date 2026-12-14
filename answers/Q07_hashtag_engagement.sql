-- ==============================================================
-- Q7. Hashtags with Highest Engagement
-- ==============================================================
-- Objective : Calculate total engagement (likes + comments) for each hashtag.
-- Tables    : hashtags, post_hashtags, posts, likes, comments
-- --------------------------------------------------------------
USE Social_Media;

SELECT  h.hashtag_id,
        h.tag_name,
        SUM(p_eng.total_engagement) AS total_engagement
FROM hashtags AS h
JOIN post_hashtags AS ph
    ON h.hashtag_id = ph.hashtag_id
JOIN (
    SELECT  p.post_id,
            COUNT(DISTINCT l.like_id) + COUNT(DISTINCT c.comment_id) AS total_engagement
    FROM posts AS p
    LEFT JOIN likes AS l
        ON p.post_id = l.post_id
    LEFT JOIN comments AS c
        ON p.post_id = c.post_id
    GROUP BY p.post_id) AS p_eng
    ON ph.post_id = p_eng.post_id
GROUP BY h.hashtag_id, h.tag_name
ORDER BY total_engagement DESC;

-- Approach:
--   Compute engagement (likes + comments) per post first, then roll it up to
--   each hashtag through post_hashtags.
--   Joining likes AND comments to the same post produces a likes x comments
--   cross product, so COUNT(DISTINCT ...) is used to keep the counts correct.

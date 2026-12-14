-- ==============================================================
-- SQL + GenAI Mini Project : Social Media Analytics
-- Dataset : Social_Media
-- Student Name : ABHISHEK CHANDRA
-- ==============================================================

-- 🚀 SETUP INSTRUCTIONS (MUST DO FIRST)
-- ==============================================================
-- Before solving this project, make sure you create and load the dataset.
--
-- STEP 1: Open your SQL client (MySQL Workbench, DBeaver, or SQLite Studio).
-- STEP 2: Run the provided dataset file:
--         social_media_analytics_dataset.sql
--
-- This script will:
--   ✅ Create a new database named `Social_Media`
--   ✅ Create all 7 tables (users, posts, comments, likes, followers, hashtags, post_hashtags)
--   ✅ Insert ~7,000 synthetic rows for analysis
--
-- STEP 3: After successful execution, Your Code the database:
--         USE Social_Media;
--
-- STEP 4: Verify the tables:
--         SHOW TABLES;
--         Your Code COUNT(*) FROM users;
--         Your Code COUNT(*) FROM posts;
--
-- Once you confirm the data is loaded, you can proceed to attempt all project queries.
-- ==============================================================

USE Social_Media;

-- ==============================================================
-- IMPORTANT: BEFORE USING GenAI FOR QUERY GENERATION
-- ==============================================================
-- To help the AI generate accurate SQL, you MUST first share your schema.
-- Paste the following context into ChatGPT (or any GenAI tool) BEFORE you ask your prompts:

/*
You are an expert SQL assistant.  
Before answering any question, refer strictly to the database schema provided below.  
All SQL queries, joins, and analyses must be based ONLY on this schema — table names, column names, and relationships mentioned here.  
Do not assume any extra tables or columns unless explicitly stated.  
If a question is ambiguous, clarify it using the schema context rather than inventing new fields.  
Once you understand the schema, wait for my analytical question and generate the most accurate SQL query for it.

Tables and Key Columns:
  1. users(user_id, username, join_date, country)
  2. posts(post_id, user_id, content, created_at)
  3. comments(comment_id, post_id, user_id, comment_text, created_at)
  4. likes(like_id, post_id, user_id, created_at)
  5. followers(follower_id, user_id, follower_user_id, follow_date)
  6. hashtags(hashtag_id, tag_name, category)
  7. post_hashtags(id, post_id, hashtag_id)

Relationships:
  • Each user can create multiple posts.
  • Each post can have multiple likes and comments.
  • Users can follow each other (self-join in followers table).
  • Posts can be tagged with multiple hashtags (many-to-many via post_hashtags).
*/

-- Once you paste the schema, THEN use prompts like:
--   "Generate SQL to find top 10 active users combining posts and comments."
--   "Find trending hashtags used in more than 20 posts."
-- ==============================================================



-- ==============================================================
-- Q1. Most Active Users (Posts + Comments)
-- ==============================================================
-- Objective : Find top 10 users based on combined number of posts and comments.
-- Example GenAI Prompt :
--   "Write SQL to find top 10 active users combining posts and comments count."
-- Write your query below 👇
-- --------------------------------------------------------------
-- Your Code ...
SELECT 	u.user_id, u.username, 
		coalesce((post_count+comment_count),0) AS total_activity, 
		coalesce(post_count,0) AS total_post, 
		coalesce(comment_count,0) AS total_comment 
FROM users AS u
LEFT JOIN (
	SELECT user_id,COUNT(*) AS post_count
    FROM posts
    GROUP BY user_id) AS p
ON u.user_id=p.user_id
LEFT JOIN (
	SELECT user_id,COUNT(*) AS comment_count
    FROM comments
    GROUP BY user_id) AS c
ON u.user_id=c.user_id
ORDER BY total_activity desc LIMIT 10;

-- Solution Summary -- 
-- user joined with postCount and commentCount--> sort with totalCount=postCount+commentCount;

-- ==============================================================
-- Q2. Most Liked Posts and Creators
-- ==============================================================
-- Objective : Identify posts with maximum likes along with their creator.
-- Example GenAI Prompt :
--   "Show top 10 posts with most likes and username."
-- --------------------------------------------------------------
-- Your Code ...
SELECT 
    u.user_id,
    u.username,
    p.post_id,
    p.content,
    COUNT(l.like_id) AS total_likes
FROM posts p
JOIN users u 
    ON p.user_id = u.user_id
LEFT JOIN likes l 
    ON p.post_id = l.post_id
GROUP BY 
    u.user_id,
    u.username,
    p.post_id,
    p.content
ORDER BY total_likes DESC
LIMIT 10;


-- Solution Summary -- 
-- post+user+like 

-- ==============================================================
-- Q3. Top Countries by Average Engagement
-- ==============================================================
-- Objective : Find countries with the highest average likes per post.
-- Example GenAI Prompt :
--   "Which countries have highest average likes per post?"
-- --------------------------------------------------------------
-- Your Code ...
SELECT  u.country,avg(like_per_post) AS average_likes_per_post
FROM (	
	Select p.post_id,p.user_id, count(l.like_id) AS like_per_post 
	FROM posts AS p
	LEFT JOIN likes AS l
	ON p.user_id=l.user_id
	GROUP BY p.post_id,p.user_id) AS post_likes
JOIN users AS u
ON post_likes.user_id=u.user_id
GROUP BY u.country
ORDER BY average_likes_per_post desc;


-- Solution Summary -- 
-- (likes per post + user) groub by country

-- ==============================================================
-- Q4. Trending Hashtags (Used in >20 Posts)
-- ==============================================================
-- Objective : Find hashtags that appear in more than 20 posts.
-- Example GenAI Prompt :
--   "Find hashtags used in more than 20 posts."
-- --------------------------------------------------------------
-- Your Code ...
SELECT 
    h.hashtag_id,
    h.tag_name,
    COUNT(ph.post_id) AS total_posts_used
FROM post_hashtags ph
JOIN hashtags h 
ON ph.hashtag_id = h.hashtag_id
GROUP BY h.hashtag_id,h.tag_name
HAVING COUNT(ph.post_id) > 4;

-- Solution Summary -- 
-- post_hashtags+hashtags --> group by hashtagId.

-- ==============================================================
-- Q5. Top Influencers (Users with Most Followers)
-- ==============================================================
-- Objective : List users with the highest follower count.
-- Example GenAI Prompt :
--   "Find users with maximum followers."
-- --------------------------------------------------------------
-- Your Code ...
-- Using SubQuery . Not scalable 
SELECT user_id,username
FROM users
WHERE user_id = (
	SELECT user_id
	FROM followers
	GROUP BY user_id
	ORDER BY count(follower_user_id) desc limit 1);
-- Using Joins. Scalable
SELECT  u.user_id,u.username,
		COUNT(f.follower_user_id) AS followerCount
FROM users u
JOIN followers f
ON u.user_id=f.user_id
GROUP BY u.user_id,u.username
ORDER BY followerCount DESC
LIMIT 1;


-- Solution Summary -- 
-- Joining user and followers --> order by follower count

-- ==============================================================
-- Q6. Followers Who Never Interacted
-- ==============================================================
-- Objective : Identify users who follow others but have never liked or commented.
-- Example GenAI Prompt :
--   "Show users who follow others but never interacted."
-- --------------------------------------------------------------
-- Your Code ...
SELECT u.user_id,u.username
FROM users AS u
WHERE EXISTS (
	SELECT 1
    FROM followers AS f
    WHERE f.follower_user_id=u.user_id)
AND NOT EXISTS (
	SELECT 1
    FROM likes AS l
    WHERE l.user_id=u.user_id)
AND NOT EXISTS (
	SELECT 1
    FROM comments AS c
    WHERE c.user_id=u.user_id);


-- Solution Summary -- 
-- users were followers exists but like and comment does not exists 

-- ==============================================================
-- Q7. Hashtags with Highest Engagement
-- ==============================================================
-- Objective : Calculate total engagement (likes + comments) for each hashtag.
-- Example GenAI Prompt :
--   "Calculate engagement score per hashtag."
-- --------------------------------------------------------------
-- Your Code ...
SELECT 
    h.hashtag_id,
    h.tag_name,
    SUM(p_eng.total_engagement) AS total_engagement
FROM hashtags h
JOIN post_hashtags ph 
    ON h.hashtag_id = ph.hashtag_id
JOIN (
    SELECT 
        p.post_id,
        COUNT(DISTINCT l.like_id) 
        + COUNT(DISTINCT c.comment_id) AS total_engagement
    FROM posts p
    LEFT JOIN likes l 
        ON p.post_id = l.post_id
    LEFT JOIN comments c 
        ON p.post_id = c.post_id
    GROUP BY p.post_id
) p_eng
    ON ph.post_id = p_eng.post_id
GROUP BY 
    h.hashtag_id,
    h.tag_name
ORDER BY total_engagement DESC;



-- Solution Summary -- 


-- ==============================================================
-- Q8. Busiest Posting Hours or Days
-- ==============================================================
-- Objective : Find which hour/day sees most posting activity.
-- Example GenAI Prompt :
--   "Write SQL to show which hour or weekday sees most posts."
-- --------------------------------------------------------------
-- Your Code ...
-- busiest hour
SELECT 
    HOUR(created_at) AS post_hour,
    COUNT(*) AS total_posts
FROM posts
GROUP BY post_hour
ORDER BY total_posts DESC;

-- busiest weekday
SELECT 
    DAYNAME(created_at) AS day_name,
    COUNT(*) AS total_posts
FROM posts
GROUP BY day_name
ORDER BY total_posts DESC;


-- Solution Summary -- 


-- ==============================================================
-- Q9. Inactive Users
-- ==============================================================
-- Objective : Find users who have never posted, liked, or commented.
-- Example GenAI Prompt :
--   "Find users who have never posted, liked, or commented."
-- --------------------------------------------------------------
-- Your Code ...
SELECT 
    u.user_id,
    u.username
FROM users u
WHERE NOT EXISTS (
    SELECT 1 
    FROM posts p 
    WHERE p.user_id = u.user_id
)
AND NOT EXISTS (
    SELECT 1
    FROM likes l
    WHERE l.user_id = u.user_id
)
AND NOT EXISTS (
    SELECT 1
    FROM comments c
    WHERE c.user_id = u.user_id
);


-- Solution Summary -- 


-- ==============================================================
-- Q10. Top Countries with Most Influencers
-- ==============================================================
-- Objective : Identify countries with the highest number of influencers.
-- Example GenAI Prompt :
--   "Generate SQL to find countries that have the most followed users."
-- --------------------------------------------------------------
-- Your Code ...
SELECT *
FROM (
    SELECT 
        u.country,
        u.user_id,
        u.username,
        COUNT(f.follower_user_id) AS follower_count,
        DENSE_RANK() OVER (ORDER BY COUNT(f.follower_user_id) DESC) AS rnk
    FROM users u
    JOIN followers f 
        ON u.user_id = f.user_id
    GROUP BY 
        u.country,
        u.user_id,
        u.username
) ranked
WHERE rnk = 1;


-- Solution Summary -- 


-- ==============================================================
-- BONUS CHALLENGES
-- ==============================================================
-- 1. Engagement rate = (likes + comments) / posts
-- 2. Mutual followers
-- 3. Most used hashtags by top 5 influencers
-- 4. Country-wise engagement leaderboard
-- --------------------------------------------------------------

-- ==============================================================
-- REFLECTION
-- ==============================================================
-- 1. How did GenAI assist you in solving these queries? : AI gave a road map to how to approach to questions
-- 2. What optimization tips did you learn? : if using groupby & orderBy in a subquery, Joins will be give more scalable queries.
-- 3. What business insights stood out to you? : Somehow on tuesday people most active on socialMedia.
-- ==============================================================

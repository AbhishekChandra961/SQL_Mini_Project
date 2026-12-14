# Answers

Every question below is shown as **question → query → approach → sample output**.
The same queries live as standalone, runnable files next to this one.

> **About the sample output.** It was produced by loading the dataset into a
> SQLite replica and running equivalent queries (`HOUR()` / `DAYNAME()` swapped
> for `strftime`). Row *values* are what MySQL returns; where several rows tie
> (Q1, Q2) their relative order may differ.

---

## Q1. Most Active Users (Posts + Comments)
**Objective:** top 10 users by combined number of posts and comments. · [`Q01_most_active_users.sql`](Q01_most_active_users.sql)

```sql
SELECT  u.user_id, u.username,
        COALESCE((post_count + comment_count), 0) AS total_activity,
        COALESCE(post_count, 0)                   AS total_post,
        COALESCE(comment_count, 0)                AS total_comment
FROM users AS u
LEFT JOIN (SELECT user_id, COUNT(*) AS post_count    FROM posts    GROUP BY user_id) AS p ON u.user_id = p.user_id
LEFT JOIN (SELECT user_id, COUNT(*) AS comment_count FROM comments GROUP BY user_id) AS c ON u.user_id = c.user_id
ORDER BY total_activity DESC
LIMIT 10;
```

**Approach:** aggregate posts and comments per user in separate derived tables, LEFT JOIN both onto `users`, rank by the sum. Aggregating first avoids row multiplication.

**Sample output (top 3):**

| user_id | username       | total_activity | total_post | total_comment |
|--------:|----------------|---------------:|-----------:|--------------:|
| 157     | whitney74      | 9              | 3          | 6             |
| 272     | masonhenderson | 7              | 6          | 1             |
| 981     | johnjames      | 7              | 3          | 4             |

---

## Q2. Most Liked Posts and Creators
**Objective:** posts with the most likes, with their creator. · [`Q02_most_liked_posts.sql`](Q02_most_liked_posts.sql)

```sql
SELECT u.user_id, u.username, p.post_id, p.content, COUNT(l.like_id) AS total_likes
FROM posts AS p
JOIN users AS u      ON p.user_id = u.user_id
LEFT JOIN likes AS l ON p.post_id = l.post_id
GROUP BY u.user_id, u.username, p.post_id, p.content
ORDER BY total_likes DESC
LIMIT 10;
```

**Approach:** `posts` + `users` (creator) + `likes`. The LEFT JOIN keeps zero-like posts; `COUNT(l.like_id)` ignores NULLs.

**Sample output (top 3):**

| user_id | username       | post_id | total_likes |
|--------:|----------------|--------:|------------:|
| 181     | turnermichelle | 844     | 6           |
| 595     | ktaylor        | 694     | 6           |
| 949     | howebryan      | 393     | 6           |

---

## Q3. Top Countries by Average Engagement
**Objective:** countries with the highest average likes per post. · [`Q03_top_countries_by_avg_likes.sql`](Q03_top_countries_by_avg_likes.sql)

```sql
SELECT u.country, AVG(post_likes.like_per_post) AS average_likes_per_post
FROM (
    SELECT p.post_id, p.user_id, COUNT(l.like_id) AS like_per_post
    FROM posts AS p
    LEFT JOIN likes AS l ON p.post_id = l.post_id
    GROUP BY p.post_id, p.user_id) AS post_likes
JOIN users AS u ON post_likes.user_id = u.user_id
GROUP BY u.country
ORDER BY average_likes_per_post DESC;
```

**Approach:** likes per post → attach the author's country → average by country.

> **Correction vs. the original submission:** `Social Media - Question.sql` joins `posts` to `likes` on `p.user_id = l.user_id`, which counts likes the *author gave*, not likes the *post received*. It is fixed here to `p.post_id = l.post_id`. The original file is left untouched.

**Sample output (top 5):**

| country        | average_likes_per_post |
|----------------|-----------------------:|
| Mexico         | 3.00                   |
| Malta          | 2.50                   |
| Bahrain        | 2.50                   |
| Uzbekistan     | 2.33                   |
| Western Sahara | 2.25                   |

---

## Q4. Trending Hashtags (Used in >20 Posts)
**Objective:** hashtags that appear in more than 20 posts. · [`Q04_trending_hashtags.sql`](Q04_trending_hashtags.sql)

```sql
SELECT h.hashtag_id, h.tag_name, COUNT(ph.post_id) AS total_posts_used
FROM post_hashtags AS ph
JOIN hashtags AS h ON ph.hashtag_id = h.hashtag_id
GROUP BY h.hashtag_id, h.tag_name
HAVING COUNT(ph.post_id) > 4;
```

**Approach:** `post_hashtags` + `hashtags`, group by hashtag, filter with `HAVING`.

> **Threshold note:** this dataset is small (1,000 rows per table); the most-used hashtag appears in only 5 posts, so the literal `> 20` returns **0 rows**. The threshold is lowered to `> 4` to show meaningful output. Change `4` to `20` for the literal version.

**Sample output:**

| hashtag_id | tag_name    | total_posts_used |
|-----------:|-------------|-----------------:|
| 487        | #population | 5                |
| 809        | #so         | 5                |

---

## Q5. Top Influencers (Users with Most Followers)
**Objective:** users with the highest follower count. · [`Q05_top_influencers.sql`](Q05_top_influencers.sql)

```sql
-- Preferred: join (also returns the count)
SELECT u.user_id, u.username, COUNT(f.follower_user_id) AS followerCount
FROM users AS u
JOIN followers AS f ON u.user_id = f.user_id
GROUP BY u.user_id, u.username
ORDER BY followerCount DESC
LIMIT 1;
```

**Approach:** in `followers`, `user_id` is the person being followed and `follower_user_id` is the follower. Count followers per `user_id`. A subquery version is also in the `.sql` file; the join is preferred because it also returns the count and extends easily to a top-N list.

**Sample output (with `LIMIT 3`; the query as written returns only the first row):**

| user_id | username  | followerCount |
|--------:|-----------|--------------:|
| 391     | vthomas   | 6             |
| 494     | christy26 | 5             |
| 987     | corey63   | 5             |

---

## Q6. Followers Who Never Interacted
**Objective:** users who follow others but have never liked or commented. · [`Q06_followers_who_never_interacted.sql`](Q06_followers_who_never_interacted.sql)

```sql
SELECT u.user_id, u.username
FROM users AS u
WHERE EXISTS     (SELECT 1 FROM followers AS f WHERE f.follower_user_id = u.user_id)
  AND NOT EXISTS (SELECT 1 FROM likes     AS l WHERE l.user_id = u.user_id)
  AND NOT EXISTS (SELECT 1 FROM comments  AS c WHERE c.user_id = u.user_id);
```

**Approach:** correlated `EXISTS` / `NOT EXISTS` — stops at the first match and is NULL-safe (unlike `NOT IN`).

**Sample output:** 85 users, e.g. `kendra24` (6), `blakejoel` (14), `dmccormick` (17), `rachel34` (18), `taylorcynthia` (41).

---

## Q7. Hashtags with Highest Engagement
**Objective:** total engagement (likes + comments) per hashtag. · [`Q07_hashtag_engagement.sql`](Q07_hashtag_engagement.sql)

```sql
SELECT h.hashtag_id, h.tag_name, SUM(p_eng.total_engagement) AS total_engagement
FROM hashtags AS h
JOIN post_hashtags AS ph ON h.hashtag_id = ph.hashtag_id
JOIN (
    SELECT p.post_id,
           COUNT(DISTINCT l.like_id) + COUNT(DISTINCT c.comment_id) AS total_engagement
    FROM posts AS p
    LEFT JOIN likes    AS l ON p.post_id = l.post_id
    LEFT JOIN comments AS c ON p.post_id = c.post_id
    GROUP BY p.post_id) AS p_eng ON ph.post_id = p_eng.post_id
GROUP BY h.hashtag_id, h.tag_name
ORDER BY total_engagement DESC;
```

**Approach:** engagement per post first, then roll up to each hashtag via `post_hashtags`. Joining both likes and comments to a post creates a likes × comments cross product, so `COUNT(DISTINCT …)` keeps the numbers correct.

**Sample output (top 3):**

| hashtag_id | tag_name    | total_engagement |
|-----------:|-------------|-----------------:|
| 487        | #population | 13               |
| 224        | #prove      | 12               |
| 488        | #oil        | 12               |

---

## Q8. Busiest Posting Hours or Days
**Objective:** which hour / weekday sees the most posts. · [`Q08_busiest_posting_times.sql`](Q08_busiest_posting_times.sql)

```sql
-- busiest hour
SELECT HOUR(created_at) AS post_hour, COUNT(*) AS total_posts
FROM posts GROUP BY post_hour ORDER BY total_posts DESC;

-- busiest weekday
SELECT DAYNAME(created_at) AS day_name, COUNT(*) AS total_posts
FROM posts GROUP BY day_name ORDER BY total_posts DESC;
```

**Approach:** extract `HOUR()` / `DAYNAME()` from `created_at` and count posts per bucket.

**Sample output:**

Busiest weekdays:

| day_name  | total_posts |
|-----------|------------:|
| Tuesday   | 153         |
| Saturday  | 151         |
| Monday    | 150         |

Busiest hours (top 3):

| post_hour | total_posts |
|----------:|------------:|
| 5         | 54          |
| 3         | 53          |
| 22        | 52          |

---

## Q9. Inactive Users
**Objective:** users who have never posted, liked, or commented. · [`Q09_inactive_users.sql`](Q09_inactive_users.sql)

```sql
SELECT u.user_id, u.username
FROM users AS u
WHERE NOT EXISTS (SELECT 1 FROM posts    AS p WHERE p.user_id = u.user_id)
  AND NOT EXISTS (SELECT 1 FROM likes    AS l WHERE l.user_id = u.user_id)
  AND NOT EXISTS (SELECT 1 FROM comments AS c WHERE c.user_id = u.user_id);
```

**Approach:** an anti-join across the three activity tables.

**Sample output:** 47 users, e.g. `blakejoel` (14), `dmccormick` (17), `rachel34` (18), `fbarnes` (85), `jamesjohnston` (99).

---

## Q10. Top Countries with Most Influencers
**Objective:** countries with the highest number of influencers. · [`Q10_countries_with_most_influencers.sql`](Q10_countries_with_most_influencers.sql)

```sql
SELECT *
FROM (
    SELECT u.country, u.user_id, u.username,
           COUNT(f.follower_user_id) AS follower_count,
           DENSE_RANK() OVER (ORDER BY COUNT(f.follower_user_id) DESC) AS rnk
    FROM users AS u
    JOIN followers AS f ON u.user_id = f.user_id
    GROUP BY u.country, u.user_id, u.username
) AS ranked
WHERE rnk = 1;
```

**Approach:** count followers per user, rank with `DENSE_RANK()` (ties share a rank), keep rank 1 — the most-followed user(s) and their country. Needs MySQL 8.0+.

**Sample output:**

| country    | user_id | username | follower_count | rnk |
|------------|--------:|----------|---------------:|----:|
| Kazakhstan | 391     | vthomas  | 6              | 1   |

---

## Reflection

1. **How did GenAI assist?** It gave a road map for how to approach each question.
2. **Optimisation tip learned:** when a subquery needs `GROUP BY` and `ORDER BY`, a join-based version scales better.
3. **Business insight:** Tuesday is the most active posting day.

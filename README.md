# SQL Mini Project — Social Media Analytics

A SQL + GenAI mini project from the Imarticus Data Science programme. Ten
analytical questions are answered against a synthetic social-media database
(`Social_Media`) using joins, subqueries, `EXISTS` / `NOT EXISTS`, aggregation
and window functions.

**Author:** Abhishek Chandra · **Database:** MySQL 8.0+

---

## Quick start for a reviewer

| I want to…                              | Open                                                       |
|-----------------------------------------|------------------------------------------------------------|
| Read the questions                      | [`questions/QUESTIONS.md`](questions/QUESTIONS.md)         |
| See each question with its answer       | [`answers/ANSWERS.md`](answers/ANSWERS.md)                 |
| Run a single solution                   | [`answers/`](answers) — one `.sql` file per question       |
| Load the data myself                    | [`social_media_analytics_dataset.sql`](social_media_analytics_dataset.sql) |
| See the original assignment file        | [`Social Media - Question.sql`](Social%20Media%20-%20Question.sql) |

## Repository structure

```
.
├── README.md                              ← you are here
├── .gitignore
│
├── social_media_analytics_dataset.sql     ← original dataset (creates DB, 7 tables, ~7,000 rows)
├── Social Media - Question.sql            ← original assignment file (questions + answers in one file)
│
├── questions/
│   └── QUESTIONS.md                       ← index of all 10 questions + bonus challenges
│
└── answers/
    ├── ANSWERS.md                         ← question → query → approach → sample output
    ├── Q01_most_active_users.sql
    ├── Q02_most_liked_posts.sql
    ├── Q03_top_countries_by_avg_likes.sql
    ├── Q04_trending_hashtags.sql
    ├── Q05_top_influencers.sql
    ├── Q06_followers_who_never_interacted.sql
    ├── Q07_hashtag_engagement.sql
    ├── Q08_busiest_posting_times.sql
    ├── Q09_inactive_users.sql
    └── Q10_countries_with_most_influencers.sql
```

The two original files are kept exactly as received. `questions/` and `answers/`
are a reader-friendly breakdown of the same work.

## Setup

1. Open MySQL Workbench, DBeaver, or the `mysql` CLI.
2. Run the dataset script. It creates the `Social_Media` database, all 7 tables and the data:
   ```bash
   mysql -u <user> -p < social_media_analytics_dataset.sql
   ```
3. Select the database and sanity-check it:
   ```sql
   USE Social_Media;
   SHOW TABLES;
   SELECT COUNT(*) FROM users;   -- 1000
   SELECT COUNT(*) FROM posts;   -- 1000
   ```
4. Run any solution, e.g.:
   ```bash
   mysql -u <user> -p < answers/Q01_most_active_users.sql
   ```
   Each answer file starts with `USE Social_Media;`, so it runs on its own.

## Database schema

Seven tables, 1,000 rows each.

| Table            | Columns                                                  | Notes |
|------------------|----------------------------------------------------------|-------|
| `users`          | `user_id` PK, `username`, `join_date`, `country`         | |
| `posts`          | `post_id` PK, `user_id` FK, `content`, `created_at`      | one user → many posts |
| `comments`       | `comment_id` PK, `post_id` FK, `user_id` FK, `comment_text`, `created_at` | |
| `likes`          | `like_id` PK, `post_id` FK, `user_id` FK, `created_at`   | |
| `followers`      | `follower_id` PK, `user_id` FK, `follower_user_id` FK, `follow_date` | self-join on `users`; `user_id` is the person **being followed** |
| `hashtags`       | `hashtag_id` PK, `tag_name`, `category`                  | |
| `post_hashtags`  | `id` PK, `post_id` FK, `hashtag_id` FK                   | many-to-many bridge between posts and hashtags |

```
users ──< posts ──< comments >── users
            │  └──< likes    >── users
            └──< post_hashtags >── hashtags
users ──< followers >── users      (follower_user_id → user_id)
```

## Questions at a glance

| #   | Topic                                  | Main techniques |
|-----|----------------------------------------|-----------------|
| Q1  | Most active users (posts + comments)   | derived tables, `LEFT JOIN`, `COALESCE` |
| Q2  | Most liked posts and creators          | multi-table join, `GROUP BY`, `COUNT` |
| Q3  | Countries by average likes per post    | nested aggregation (count, then average) |
| Q4  | Trending hashtags                      | `GROUP BY` + `HAVING` |
| Q5  | Top influencers                        | subquery vs join comparison |
| Q6  | Followers who never interacted         | `EXISTS` / `NOT EXISTS` |
| Q7  | Hashtag engagement                     | pre-aggregation, `COUNT(DISTINCT)` to avoid fan-out |
| Q8  | Busiest posting hour / weekday         | `HOUR()`, `DAYNAME()` |
| Q9  | Inactive users                         | anti-join with `NOT EXISTS` |
| Q10 | Countries with the most influencers    | window function `DENSE_RANK()` |

## Notes for the reader

- **Q3** — the original file joined `posts` to `likes` on `user_id` instead of
  `post_id`, which measured likes *given* rather than likes *received*. The
  `answers/` version uses the correct join; the original file is unchanged.
- **Q4** — the question asks for hashtags in more than 20 posts, but the
  busiest hashtag in this dataset appears in only 5, so `> 20` returns nothing.
  The solution uses `> 4`; switch it to `20` for the literal version.
- **Q10** — returns the most-followed user(s) and their country (rank 1 of a
  `DENSE_RANK`), rather than a count of influencers per country.
- **Bonus challenges** (engagement rate, mutual followers, top hashtags of top
  influencers, country leaderboard) were not attempted.
- **Q6 and Q9** return 85 and 47 users respectively on this dataset.

## Reflection

- **How did GenAI help?** It provided a road map for how to approach each question.
- **Optimisation tip:** when a subquery needs `GROUP BY` and `ORDER BY`, a join-based version scales better.
- **Business insight:** Tuesday is the most active posting day (153 of 1,000 posts).

# Questions

Ten analytical questions on the `Social_Media` database, plus bonus challenges.
Each question links to its solution in [`answers/`](../answers). The full
write-up with sample output is in [`answers/ANSWERS.md`](../answers/ANSWERS.md).

| #   | Question                              | Objective                                                          | Solution |
|-----|---------------------------------------|--------------------------------------------------------------------|----------|
| Q1  | Most Active Users (Posts + Comments)  | Top 10 users by combined number of posts and comments              | [Q01](../answers/Q01_most_active_users.sql) |
| Q2  | Most Liked Posts and Creators         | Posts with the most likes, along with their creator                | [Q02](../answers/Q02_most_liked_posts.sql) |
| Q3  | Top Countries by Average Engagement   | Countries with the highest average likes per post                  | [Q03](../answers/Q03_top_countries_by_avg_likes.sql) |
| Q4  | Trending Hashtags (Used in >20 Posts) | Hashtags that appear in more than 20 posts                         | [Q04](../answers/Q04_trending_hashtags.sql) |
| Q5  | Top Influencers                       | Users with the highest follower count                              | [Q05](../answers/Q05_top_influencers.sql) |
| Q6  | Followers Who Never Interacted        | Users who follow others but have never liked or commented          | [Q06](../answers/Q06_followers_who_never_interacted.sql) |
| Q7  | Hashtags with Highest Engagement      | Total engagement (likes + comments) per hashtag                    | [Q07](../answers/Q07_hashtag_engagement.sql) |
| Q8  | Busiest Posting Hours or Days         | Which hour / weekday sees the most posting activity                | [Q08](../answers/Q08_busiest_posting_times.sql) |
| Q9  | Inactive Users                        | Users who have never posted, liked, or commented                   | [Q09](../answers/Q09_inactive_users.sql) |
| Q10 | Top Countries with Most Influencers   | Countries with the highest number of influencers                   | [Q10](../answers/Q10_countries_with_most_influencers.sql) |

## Bonus challenges (not attempted)

1. Engagement rate = (likes + comments) / posts
2. Mutual followers
3. Most used hashtags by top 5 influencers
4. Country-wise engagement leaderboard

## Example GenAI prompts from the brief

The assignment suggested giving the AI the schema first, then prompting, for example:

| Q   | Prompt |
|-----|--------|
| Q1  | "Write SQL to find top 10 active users combining posts and comments count." |
| Q2  | "Show top 10 posts with most likes and username." |
| Q3  | "Which countries have highest average likes per post?" |
| Q4  | "Find hashtags used in more than 20 posts." |
| Q5  | "Find users with maximum followers." |
| Q6  | "Show users who follow others but never interacted." |
| Q7  | "Calculate engagement score per hashtag." |
| Q8  | "Write SQL to show which hour or weekday sees most posts." |
| Q9  | "Find users who have never posted, liked, or commented." |
| Q10 | "Generate SQL to find countries that have the most followed users." |

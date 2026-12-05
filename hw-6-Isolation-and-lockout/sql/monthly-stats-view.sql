CREATE OR REPLACE VIEW v_channel_monthly_stats AS
WITH months AS (
    SELECT date_trunc('month', created_at)::date AS month_start
    FROM video
    UNION
    SELECT date_trunc('month', created_at)::date
    FROM video_like
    UNION
    SELECT date_trunc('month', created_at)::date
    FROM comment
    UNION
    SELECT date_trunc('month', created_at)::date
    FROM subscription
    UNION
    SELECT date_trunc('month', now())::date
),
published_videos AS (
    SELECT v.channel_id,
           date_trunc('month', v.created_at)::date AS month_start,
           count(*) AS videos_count
    FROM video AS v
    GROUP BY v.channel_id, date_trunc('month', v.created_at)::date
),
video_likes AS (
    SELECT v.channel_id,
           date_trunc('month', vl.created_at)::date AS month_start,
           count(DISTINCT vl.channel_id) AS unique_likers
    FROM video AS v
    JOIN video_like AS vl ON vl.video_id = v.id
    GROUP BY v.channel_id, date_trunc('month', vl.created_at)::date
),
video_comments AS (
    SELECT v.channel_id,
           date_trunc('month', cm.created_at)::date AS month_start,
           count(DISTINCT cm.channel_id) AS unique_commenters
    FROM video AS v
    JOIN comment AS cm ON cm.video_id = v.id
    GROUP BY v.channel_id, date_trunc('month', cm.created_at)::date
),
new_subs AS (
    SELECT s.target_channel_id AS channel_id,
           date_trunc('month', s.created_at)::date AS month_start,
           count(*) AS new_subscribers
    FROM subscription AS s
    GROUP BY s.target_channel_id, date_trunc('month', s.created_at)::date
)
SELECT m.month_start,
       c.id AS channel_id,
       c.name AS channel_name,
       c.created_at AS channel_created_at,
       coalesce(pv.videos_count, 0) AS videos_count,
       coalesce(vl.unique_likers, 0) AS unique_likers,
       coalesce(vc.unique_commenters, 0) AS unique_commenters,
       coalesce(ns.new_subscribers, 0) AS new_subscribers
FROM channel AS c
CROSS JOIN months AS m
LEFT JOIN published_videos AS pv
       ON pv.channel_id = c.id AND pv.month_start = m.month_start
LEFT JOIN video_likes AS vl
       ON vl.channel_id = c.id AND vl.month_start = m.month_start
LEFT JOIN video_comments AS vc
       ON vc.channel_id = c.id AND vc.month_start = m.month_start
LEFT JOIN new_subs AS ns
       ON ns.channel_id = c.id AND ns.month_start = m.month_start
WHERE date_trunc('month', c.created_at)::date <= m.month_start
   OR pv.videos_count IS NOT NULL
   OR vl.unique_likers IS NOT NULL
   OR vc.unique_commenters IS NOT NULL
   OR ns.new_subscribers IS NOT NULL;

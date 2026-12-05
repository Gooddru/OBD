WITH video_stats AS (SELECT v.id                                                    AS video_id,
                            v.title                                                 AS video_title,
                            c.id                                                    AS author_id,
                            c.name                                                  AS author_name,
                            count(vl.channel_id)                                    AS total_likes,
                            count(*) FILTER (WHERE s.subscriber_channel_id IS NULL) AS non_sub_likes,
                            count(*) FILTER (WHERE s.subscriber_channel_id IS NULL)::numeric
                                / count(vl.channel_id)                              AS non_sub_share_raw
                     FROM video AS v
                              JOIN channel AS c
                                   ON c.id = v.channel_id
                              JOIN video_like AS vl
                                   ON vl.video_id = v.id
                              LEFT JOIN subscription AS s
                                        ON s.subscriber_channel_id = vl.channel_id
                                            AND s.target_channel_id = v.channel_id
                     WHERE v.created_at >= now() - interval '30 days'
                     GROUP BY v.id, v.title, c.id, c.name
                     HAVING count(vl.channel_id) >= 10
                        AND count(*) FILTER (WHERE s.subscriber_channel_id IS NULL) * 2 > count(vl.channel_id)),
     ranked_videos AS (SELECT author_id,
                              author_name,
                              video_id,
                              video_title,
                              total_likes,
                              non_sub_likes,
                              round(non_sub_share_raw, 4) AS non_sub_share,
                              row_number() OVER (
                                  PARTITION BY author_id
                                  ORDER BY non_sub_share_raw DESC, total_likes DESC, video_id ASC
                                  )                       AS rn
                       FROM video_stats)
SELECT author_id,
       author_name,
       video_id,
       video_title,
       total_likes,
       non_sub_likes,
       non_sub_share
FROM ranked_videos
WHERE rn <= 3
ORDER BY author_id, rn;
SELECT row_number() OVER (
    ORDER BY (videos_count + unique_likers + unique_commenters + new_subscribers) DESC,
        unique_likers DESC,
        unique_commenters DESC,
        new_subscribers DESC,
        videos_count DESC,
        channel_created_at ASC,
        channel_id ASC
    )                                                                       AS rank_pos,
       channel_id,
       channel_name,
       channel_created_at,
       videos_count,
       unique_likers,
       unique_commenters,
       new_subscribers,
       (videos_count + unique_likers + unique_commenters + new_subscribers) AS total_score
FROM v_channel_monthly_stats
WHERE month_start = date_trunc('month', now())::date
  AND videos_count >= 1
ORDER BY rank_pos;
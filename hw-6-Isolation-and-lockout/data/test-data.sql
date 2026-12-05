INSERT INTO account (id, email, password_hash)
VALUES (4, 'viewers@matrix.io', 'hash_viewers');

INSERT INTO channel (id, account_id, name, description, created_at)
SELECT g, 4, 'Viewer Channel ' || g, 'Тестовый зритель', now() - interval '10 days'
FROM generate_series(5, 17) AS g;

-- Два канала с такими же нулевыми показателями, как у Neo Music (id = 2):
-- id = 18 создан раньше (должен встать выше id = 2),
-- id = 19 создан в ту же секунду, что и id = 2 (должен встать ниже id = 2 из-за большего ID)
INSERT INTO channel (id, account_id, name, description, created_at)
VALUES (18, 4, 'Early Indie', 'Создан раньше', now() - interval '2 days'),
       (19, 4, 'Tie Alpha', 'Равная дата с каналом 2', (SELECT created_at FROM channel WHERE id = 2));

INSERT INTO subscription (subscriber_channel_id, target_channel_id)
SELECT g, 3
FROM generate_series(5, 10) AS g;

INSERT INTO video (id, channel_id, title, views, duration_seconds, created_at)
VALUES (20, 1, 'SQL Window Functions', 10000, 1200, now() - interval '5 hours'),
       (21, 1, 'MVCC и уровни изоляции', 15000, 1800, now() - interval '4 hours'),
       (22, 1, 'Блокировки FOR UPDATE', 9000, 900, now() - interval '3 hours'),
       (23, 1, 'Индексы GIN и GiST', 8000, 1100, now() - interval '2 hours'),
       (24, 1, 'Архивное видео (>30 дней)', 20000, 1500, now() - interval '45 days'),
       (25, 1, 'Новое видео (<10 лайков)', 1000, 600, now() - interval '1 hour'),
       (26, 3, 'Обзор PostgreSQL 17', 14000, 1000, now() - interval '6 hours'),
       (27, 3, 'Видео для подписчиков', 11000, 800, now() - interval '2 hours'),
       (28, 18, 'Дебютное видео Early', 120, 300, now() - interval '1 hour'),
       (29, 19, 'Дебютное видео Tie Alpha', 120, 300, now() - interval '1 hour');

INSERT INTO video_like (channel_id, video_id)
SELECT ch, 20
FROM unnest(ARRAY [2,3, 5,6,7,8,9,10,11,12,13,14]) AS ch;
INSERT INTO video_like (channel_id, video_id)
SELECT ch, 21
FROM unnest(ARRAY [2,3,4, 5,6,7,8,9,10,11,12,13,14,15,16]) AS ch;
INSERT INTO video_like (channel_id, video_id)
SELECT ch, 22
FROM unnest(ARRAY [2,3, 5,6,7,8,9,10,11,12]) AS ch;
INSERT INTO video_like (channel_id, video_id)
SELECT ch, 23
FROM unnest(ARRAY [2,3,4, 5,6,7,8,9,10,11,12,13]) AS ch;
INSERT INTO video_like (channel_id, video_id)
SELECT ch, 24
FROM unnest(ARRAY [5,6,7,8,9,10,11,12,13,14,15,16]) AS ch;
INSERT INTO video_like (channel_id, video_id)
SELECT ch, 25
FROM unnest(ARRAY [5,6,7,8,9,10,11,12]) AS ch;
INSERT INTO video_like (channel_id, video_id)
SELECT ch, 26
FROM unnest(ARRAY [1,4, 2,11,12,13,14,15,16,17]) AS ch;
INSERT INTO video_like (channel_id, video_id)
SELECT ch, 27
FROM unnest(ARRAY [1,4,5,6,7,8,9,10, 11,12]) AS ch;

SELECT setval(pg_get_serial_sequence('account', 'id'), (SELECT max(id) FROM account));
SELECT setval(pg_get_serial_sequence('channel', 'id'), (SELECT max(id) FROM channel));
SELECT setval(pg_get_serial_sequence('video', 'id'), (SELECT max(id) FROM video));
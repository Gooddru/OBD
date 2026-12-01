-- Исходные данные

SELECT v.id,
       v.channel_id         AS owner_channel,
       v.title,
       v.likes_count,
       count(vl.channel_id) AS actual_likes
FROM video AS v
         LEFT JOIN video_like AS vl
                   ON vl.video_id = v.id
GROUP BY v.id
ORDER BY v.id;


-- Пакетное добавление лайков (с дублем 13) и проверка идемпотентности

CALL like_videos(1, ARRAY [13, 15, 13]);
CALL like_videos(1, ARRAY [13, 15]);

SELECT id,
       likes_count
FROM video
WHERE id IN (13, 15)
ORDER BY id;


-- Отклонение всей пачки при наличии своего id (id = 10)

DELETE
FROM video_like
WHERE channel_id = 1
  AND video_id = 13;

CALL like_videos(1, ARRAY [13, 10]);

-- 1) в video_like для канала 1 остались только id 14 и 15 (id 13 нет):
SELECT *
FROM video_like
WHERE channel_id = 1
ORDER BY video_id;

-- 2) счётчики id 10 и 13 не изменились (3 и 0):
SELECT id,
       likes_count
FROM video
WHERE id IN (10, 13)
ORDER BY id;


--Прямой INSERT в обход процедуры (чужое id 13 + своё id 11)

INSERT INTO video_like (channel_id, video_id)
VALUES (1, 13),
       (1, 11);


--Итоговая сверка: likes_count = COUNT(*) из video_like для всех id

SELECT v.id,
       v.likes_count,
       count(vl.channel_id) AS real_count
FROM video AS v
         LEFT JOIN video_like AS vl
                   ON vl.video_id = v.id
GROUP BY v.id
ORDER BY v.id;
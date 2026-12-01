-- 1. BEFORE-триггер: запрет лайкать собственные видео
--    Срабатывает как при вызове процедуры, так и при прямом INSERT / UPDATE

CREATE OR REPLACE FUNCTION check_self_like()
    RETURNS trigger
    LANGUAGE plpgsql
AS
$$
BEGIN
    IF EXISTS (SELECT 1
               FROM video v
               WHERE v.id = NEW.video_id
                 AND v.channel_id = NEW.channel_id) THEN
        RAISE EXCEPTION 'Канал % не может лайкать своё видео с ID %',
            NEW.channel_id, NEW.video_id;
    END IF;

    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_self_like ON video_like;
CREATE TRIGGER trg_self_like
    BEFORE INSERT OR UPDATE
    ON video_like
    FOR EACH ROW
EXECUTE FUNCTION check_self_like();


-- 2. AFTER-триггер: автоматический пересчёт video.likes_count

CREATE OR REPLACE FUNCTION bump_likes()
    RETURNS trigger
    LANGUAGE plpgsql
AS
$$
BEGIN
    IF TG_OP = 'INSERT' THEN
        UPDATE video
        SET likes_count = likes_count + 1
        WHERE id = NEW.video_id;

    ELSIF TG_OP = 'DELETE' THEN
        UPDATE video
        SET likes_count = likes_count - 1
        WHERE id = OLD.video_id;

    ELSIF TG_OP = 'UPDATE' AND OLD.video_id <> NEW.video_id THEN
        UPDATE video
        SET likes_count = likes_count - 1
        WHERE id = OLD.video_id;

        UPDATE video
        SET likes_count = likes_count + 1
        WHERE id = NEW.video_id;
    END IF;

    RETURN NULL;
END;
$$;

DROP TRIGGER IF EXISTS trg_bump_likes ON video_like;
CREATE TRIGGER trg_bump_likes
    AFTER INSERT OR UPDATE OR DELETE
    ON video_like
    FOR EACH ROW
EXECUTE FUNCTION bump_likes();

-- 3. STATEMENT-триггер на случай полной очистки таблицы (TRUNCATE)

CREATE OR REPLACE FUNCTION reset_likes()
    RETURNS trigger
    LANGUAGE plpgsql
AS
$$
BEGIN
    UPDATE video
    SET likes_count = 0
    WHERE id > 0;
    RETURN NULL;
END;
$$;

DROP TRIGGER IF EXISTS trg_reset_likes ON video_like;
CREATE TRIGGER trg_reset_likes
    AFTER TRUNCATE
    ON video_like
    FOR EACH STATEMENT
EXECUTE FUNCTION reset_likes();


-- 4. Первичная синхронизация счётчиков для записей из sample-data.sql

UPDATE video AS v
SET likes_count = (SELECT count(*)
                   FROM video_like AS vl
                   WHERE vl.video_id = v.id)
WHERE v.id > 0;


-- 5. Хранимая процедура пакетного проставления лайков
--    Работает только с таблицей video_like, идемпотентна и атомарна
CREATE OR REPLACE PROCEDURE like_videos(p_liker bigint, p_video_ids bigint[])
    LANGUAGE plpgsql
AS
$$
BEGIN
    IF p_video_ids IS NULL OR cardinality(p_video_ids) = 0 THEN
        RETURN;
    END IF;

    INSERT INTO video_like (channel_id, video_id)
    SELECT DISTINCT p_liker, vid
    FROM unnest(p_video_ids) AS vid
    WHERE vid IS NOT NULL
    ON CONFLICT (channel_id, video_id) DO NOTHING;
END;
$$;
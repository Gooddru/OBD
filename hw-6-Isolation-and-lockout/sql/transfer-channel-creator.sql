CREATE OR REPLACE FUNCTION transfer_channel_creator(
    p_channel_id bigint,
    p_new_creator_channel_id bigint
)
    RETURNS void
    LANGUAGE plpgsql
AS
$$
DECLARE
    v_candidate_role text;
    v_old_creator_id bigint;
BEGIN
    PERFORM 1
    FROM channel
    WHERE id = p_channel_id
    FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Канал с ID % не найден', p_channel_id;
    END IF;

    PERFORM 1
    FROM channel_member
    WHERE channel_id = p_channel_id
    ORDER BY member_channel_id
    FOR UPDATE;

    SELECT role
    INTO v_candidate_role
    FROM channel_member
    WHERE channel_id = p_channel_id
      AND member_channel_id = p_new_creator_channel_id;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Канал % не является участником канала %',
            p_new_creator_channel_id, p_channel_id;
    END IF;

    IF v_candidate_role = 'creator' THEN
        RETURN;
    END IF;

    SELECT member_channel_id
    INTO v_old_creator_id
    FROM channel_member
    WHERE channel_id = p_channel_id
      AND role = 'creator';

    IF NOT FOUND THEN
        RAISE EXCEPTION 'У канала % отсутствует текущий создатель', p_channel_id;
    END IF;

    UPDATE channel_member
    SET role = 'user'
    WHERE channel_id = p_channel_id
      AND member_channel_id = v_old_creator_id;

    UPDATE channel_member
    SET role = 'creator'
    WHERE channel_id = p_channel_id
      AND member_channel_id = p_new_creator_channel_id;
END;
$$;

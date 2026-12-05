SELECT transfer_channel_creator(1, 3);
SELECT *
FROM channel_member
WHERE channel_id = 1
ORDER BY member_channel_id;

SELECT transfer_channel_creator(1, 4);
SELECT *
FROM channel_member
WHERE channel_id = 1
ORDER BY member_channel_id;
BEGIN ISOLATION LEVEL READ COMMITTED;

SELECT a.id
FROM account AS a
         JOIN channel AS c
              ON c.account_id = a.id
WHERE c.id = :channel_id
    FOR UPDATE OF a;

DELETE
FROM channel AS target
WHERE target.id = :channel_id
  AND (SELECT count(*)
       FROM channel AS c
       WHERE c.account_id = target.account_id) > 1
RETURNING target.id, target.account_id, target.name;

COMMIT;
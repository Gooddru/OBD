# ДЗ № 5. Триггеры и хранимые процедуры

## Цель работы

Реализовать в PostgreSQL запрет на лайки собственных видео, автоматический
пересчёт счётчиков лайков и процедуру для пакетного добавления лайков.

## Структура

- [data/schema.sql](data/schema.sql) — схема видеоплатформы. Скрипт удаляет и
  пересоздаёт одноимённые таблицы, поэтому выполняйте его в отдельной базе.
- [data/sample-data.sql](data/sample-data.sql) — тестовые аккаунты, каналы, видео
  и лайки.
- [sql/triggers-and-procedure.sql](sql/triggers-and-procedure.sql) — триггеры,
  функции и процедура `like_videos`.
- [tests/trigger-procedure-scenarios.sql](tests/trigger-procedure-scenarios.sql) —
  демонстрация сценариев и сверка счётчиков.
- [report/hw5-report.pdf](report/hw5-report.pdf) — отчёт по работе.
- [screenshots/](screenshots/) — снимки результатов выполнения.

## Запуск

Нужен PostgreSQL 14 или новее. Создайте отдельную базу, затем выполните скрипты
по порядку из корня репозитория:

```bash
createdb hw5
psql -d hw5 -f hw5-triggers-and-procedures/data/schema.sql
psql -d hw5 -f hw5-triggers-and-procedures/data/sample-data.sql
psql -d hw5 -f hw5-triggers-and-procedures/sql/triggers-and-procedure.sql
psql -d hw5 -f hw5-triggers-and-procedures/tests/trigger-procedure-scenarios.sql
```

Либо запустите их из интерактивного `psql`:

```sql
\i hw5-triggers-and-procedures/data/schema.sql
\i hw5-triggers-and-procedures/data/sample-data.sql
\i hw5-triggers-and-procedures/sql/triggers-and-procedure.sql
\i hw5-triggers-and-procedures/tests/trigger-procedure-scenarios.sql
```

`tests/trigger-procedure-scenarios.sql` намеренно выполняет операции, которые
должны быть отклонены: попытку лайкнуть своё видео через процедуру и прямой
`INSERT`. Сообщения об этих ошибках ожидаемы; после каждой попытки сценарий
проверяет, что некорректные изменения не попали в таблицу.

## Что проверяет решение

1. `check_self_like` — `BEFORE`-триггер, запрещающий каналу лайкать видео,
   принадлежащее этому же каналу; правило действует и для прямого изменения
   `video_like`.
2. `bump_likes` — `AFTER`-триггер, который увеличивает или уменьшает
   `video.likes_count` при добавлении, удалении или переносе лайка.
3. `reset_likes` — statement-level триггер, обнуляющий счётчики при `TRUNCATE`.
4. `like_videos` — процедура пакетного добавления лайков. Повторные и
   дублирующиеся идентификаторы не создают дубликатов; если в пачке есть
   запрещённый лайк, вся команда завершается ошибкой.
5. Начальная синхронизация `likes_count` с количеством строк в `video_like`.

Итоговая проверка в тестовом сценарии сравнивает счётчик каждого видео с
фактическим количеством лайков.

## Снимки результатов

- [Снимок 1](screenshots/screenshot_01.png)
- [Снимок 2](screenshots/screenshot_02.png)
- [Снимок 3](screenshots/screenshot_03.png)
- [Снимок 4](screenshots/screenshot_04.png)
- [Снимок 5](screenshots/screenshot_05.png)
- [Снимок 6](screenshots/screenshot_06.png)
- [Снимок 7](screenshots/screenshot_07.png)
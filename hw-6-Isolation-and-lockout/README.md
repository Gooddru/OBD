# ДЗ № 6. Уровни изоляции и блокировки

## Цель работы

Закрепить работу с уровнями изоляции транзакций, блокирующими операторами
`FOR UPDATE` и безопасным удалением канала.

## Структура

- [data/schema.sql](data/schema.sql) — схема видеоплатформы.
- [data/sample-data.sql](data/sample-data.sql) — базовые аккаунты, каналы, видео
  и связи.
- [data/test-data.sql](data/test-data.sql) — дополнительные данные для проверки
  представления, рейтинга и передачи роли создателя.
- [sql/monthly-stats-view.sql](sql/monthly-stats-view.sql) — представление
  месячной активности каналов.
- [sql/top-videos.sql](sql/top-videos.sql) — рейтинг лучших видео каналов.
- [sql/transfer-channel-creator.sql](sql/transfer-channel-creator.sql) —
  блокирующая функция передачи роли создателя.
- [sql/safe-delete.sql](sql/safe-delete.sql) — безопасное удаление канала с
  блокировкой аккаунта и проверкой наличия других каналов.
- [tests/](tests/) — сценарии проверки представления, передачи роли, удаления
  и выборок.
- [results/](results/) — CSV-файлы с результатами выполнения запросов.
- [screenshots/](screenshots/) — снимки результатов работы.
- [report/hw6-report.pdf](report/hw6-report.pdf) — отчёт по выполненной работе.

## Запуск

Нужен PostgreSQL 14 или новее. Создайте отдельную базу и выполните скрипты из
корня репозитория:

```bash
createdb hw6
psql -d hw6 -f hw-6-Isolation-and-lockout/data/schema.sql
psql -d hw6 -f hw-6-Isolation-and-lockout/data/sample-data.sql
psql -d hw6 -f hw-6-Isolation-and-lockout/data/test-data.sql
psql -d hw6 -f hw-6-Isolation-and-lockout/sql/monthly-stats-view.sql
psql -d hw6 -f hw-6-Isolation-and-lockout/sql/transfer-channel-creator.sql
```

Затем выполните проверочные запросы:

```bash
psql -d hw6 -f hw-6-Isolation-and-lockout/sql/top-videos.sql
psql -d hw6 -f hw-6-Isolation-and-lockout/tests/view-check.sql
psql -d hw6 -f hw-6-Isolation-and-lockout/tests/members-check.sql
psql -d hw6 -f hw-6-Isolation-and-lockout/tests/transfer-scenarios.sql
psql -d hw6 -f hw-6-Isolation-and-lockout/tests/verify.sql
```

Для выполнения `safe-delete.sql` задайте номер канала через переменную `psql`
и запустите скрипт интерактивно:

```sql
\set channel_id 3
\i hw-6-Isolation-and-lockout/sql/safe-delete.sql
```

Скрипт не удалит канал, если это единственный канал аккаунта.

## Что проверяет решение

1. Представление `v_channel_monthly_stats` формирует помесячную статистику
   каналов: опубликованные видео, уникальные лайки, уникальные комментарии и
   новые подписки.
2. Запрос топ-видео выбирает видео за последние 30 дней с минимум 10 лайками,
   доля лайков не от подписчиков должна превышать половину общего числа.
3. Функция `transfer_channel_creator` проверяет канал и нового создателя,
   снимает роль со старого создателя и назначает роль новому. Блокировки
   исключают изменение строки участника в параллельной транзакции.
4. Безопасное удаление сначала блокирует аккаунт канала, а затем проверяет,
   что у аккаунта остаётся хотя бы один другой канал. Транзакция использует
   `READ COMMITTED`.
5. Проверочные сценарии сверяют роли участников, месячную статистику, выборку
   топ-видео и состояние каналов после передачи роли.

## Результаты

CSV-файлы в [results/](results/) содержат выборки основных проверок:

- `top-videos.csv` — рейтинг топ-видео;
- `monthly-channel-ranking.csv` — месячный рейтинг каналов;
- `monthly-stats.csv` — помесячная статистика каналов;
- `initial-channel-roles.csv` — начальные роли участников канала;
- `creator-transfer-to-channel-3.csv` — роли после передачи создателя каналу 3;
- `creator-transfer-to-channel-4.csv` — роли после передачи создателя каналу 4;
- `neo-coding-channel.csv` и `neo-music-channel.csv` — каналы аккаунта 1.

## Снимки результатов

- [Снимок 1](screenshots/screenshot_01.png)
- [Снимок 2](screenshots/screenshot_02.png)
- [Снимок 3](screenshots/screenshot_03.png)
- [Снимок 4](screenshots/screenshot_04.png)
- [Снимок 5](screenshots/screenshot_05.png)
- [Снимок 6](screenshots/screenshot_06.png)
- [Снимок 7](screenshots/screenshot_07.png)
- [Снимок 8](screenshots/screenshot_08.png)
- [Снимок 9](screenshots/screenshot_09.png)
- [Снимок 10](screenshots/screenshot_10.png)
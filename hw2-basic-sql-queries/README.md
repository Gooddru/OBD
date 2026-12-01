# ДЗ № 2. Базовые SQL-запросы

## Подготовка данных

Тестовые данные генерируются скриптом
[generate-sample-data.sql](data/generate-sample-data.sql). Он добавляет каналы,
видео, подписки, лайки и комментарии со случайными значениями, поэтому
сохранённые CSV-файлы показывают один из возможных результатов и могут
отличаться после повторной генерации.

Для запуска нужна отдельная пустая база PostgreSQL со схемой из ДЗ № 1. Скрипт генерации не очищает таблицы перед вставкой.

```bash
createdb hw2
psql -d hw2 -f hw1-relational-database-design/sql/schema.sql
psql -d hw2 -f hw2-basic-sql-queries/data/generate-sample-data.sql
```

## Запросы

Запросы сгруппированы по темам в каталоге `sql/`, а примеры результатов
сохранены в `results/`. Запускайте скрипты в базе, подготовленной выше.

### Базовые запросы

- **Запрос 1:** выводит каналы аккаунта и сортирует их по дате создания.
  [SQL](sql/basic-queries/task_1.sql) · [Результат](results/basic-queries/task_1.csv)
- **Запрос 2:** выводит десять последних видео вместе с названиями каналов.
  [SQL](sql/basic-queries/task_2.sql) · [Результат](results/basic-queries/task_2.csv)
- **Запрос 3:** считает количество видео на каждом канале, в том числе на каналах без видео.
  [SQL](sql/basic-queries/task_3.sql) · [Результат](results/basic-queries/task_3.csv)
- **Запрос 4:** выводит подписки выбранного канала с названиями каналов.
  [SQL](sql/basic-queries/task_4.sql) · [Результат](results/basic-queries/task_4.csv)

### Агрегатные функции

- **Запрос 5:** считает лайки и комментарии для каждого видео отдельными
  подзапросами, чтобы соединение таблиц не увеличивало количество строк.
  [SQL](sql/aggregate-functions/task_5.sql) · [Результат](results/aggregate-functions/task_5.csv)
- **Запрос 6:** выводит каналы более чем с тремя видео, используя `HAVING`.
  [SQL](sql/aggregate-functions/task_6.sql) · [Результат](results/aggregate-functions/task_6.csv)
- **Запрос 7:** сравнивает `COUNT(*)` и `COUNT(description)`: первая функция
  считает все строки, вторая — только строки с заполненным описанием.
  [SQL](sql/aggregate-functions/task_7.sql) · [Результат](results/aggregate-functions/task_7.csv)

### Оконные функции

- **Запрос 8:** сравнивает количество лайков у каждого видео со средним показателем его канала.
  [SQL](sql/window-functions/task_8.sql) · [Результат](results/window-functions/task_8.csv)
- **Запрос 9:** выводит видео, занявшие первые три места по числу лайков в каждом
  канале; при равенстве результатов строк может быть больше трёх.
  [SQL](sql/window-functions/task_9.sql) · [Результат](results/window-functions/task_9.csv)
- **Запрос 10:** считает накопительное количество опубликованных видео для каждого канала.
  [SQL](sql/window-functions/task_10.sql) · [Результат](results/window-functions/task_10.csv)

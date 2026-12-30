-- Вкладка «Движение персонала»
-- {{#168}} в запросах: ссылка Metabase на модель из 00_model.sql.
-- [[...]]: необязательные фильтры дашборда «Отдел» и «Пол».

-- Начали работать: по годам и отделам
WITH p AS (
  SELECT * FROM {{#168}} AS m
  WHERE 1 = 1
  [[AND m.dept_name = {{dept}}]]
  [[AND m.gender = {{gender}}]]
)
SELECT CAST(YEAR(start_date) AS CHAR) AS `Год`, dept_name AS `Отдел`, COUNT(*) AS `Начали работать`
FROM p WHERE start_date < '2002-01-01'
GROUP BY 1, 2 ORDER BY 1, 2;

-- Чистое изменение численности по годам
WITH p AS (
  SELECT * FROM {{#168}} AS m
  WHERE 1 = 1
  [[AND m.dept_name = {{dept}}]]
  [[AND m.gender = {{gender}}]]
), ev AS (
  SELECT YEAR(start_date) AS y, 1 AS delta FROM p
  UNION ALL
  SELECT YEAR(end_date), -1 FROM p WHERE end_date IS NOT NULL
)
SELECT CAST(y AS CHAR) AS `Год`, SUM(delta) AS `Изменение`
FROM ev WHERE y <= 2001 GROUP BY 1 ORDER BY 1;

-- Ушли по годам
WITH p AS (
  SELECT * FROM {{#168}} AS m
  WHERE 1 = 1
  [[AND m.dept_name = {{dept}}]]
  [[AND m.gender = {{gender}}]]
)
SELECT CAST(YEAR(end_date) AS CHAR) AS `Год`, COUNT(*) AS `Ушли`
FROM p WHERE end_date < '2002-01-01'
GROUP BY 1 ORDER BY 1;

-- Стаж работающих сотрудников, лет
WITH p AS (
  SELECT * FROM {{#168}} AS m
  WHERE 1 = 1
  [[AND m.dept_name = {{dept}}]]
  [[AND m.gender = {{gender}}]]
)
SELECT TIMESTAMPDIFF(YEAR, start_date, '2002-08-01') AS `Полных лет`, COUNT(*) AS `Сотрудников`
FROM p WHERE is_active = 1
GROUP BY 1 ORDER BY 1;

-- Сводка по отделам
WITH p AS (
  SELECT * FROM {{#168}} AS m
  WHERE 1 = 1
  [[AND m.dept_name = {{dept}}]]
  [[AND m.gender = {{gender}}]]
)
SELECT dept_name AS `Отдел`, COUNT(*) AS `Всего работало`, SUM(is_active) AS `Работают сейчас`,
       COUNT(end_date) AS `Ушли`, COUNT(end_date) / COUNT(*) AS `Доля ушедших`,
       SUM(is_active = 1 AND gender = 'Женщины') / SUM(is_active) AS `Доля женщин сейчас`
FROM p GROUP BY dept_name ORDER BY SUM(is_active) DESC;

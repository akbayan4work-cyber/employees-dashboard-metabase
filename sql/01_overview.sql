-- Вкладка «Обзор»
-- {{#168}} в запросах: ссылка Metabase на модель из 00_model.sql.
-- [[...]]: необязательные фильтры дашборда «Отдел» и «Пол».

-- Сотрудников сейчас
WITH p AS (
  SELECT * FROM {{#168}} AS m
  WHERE 1 = 1
  [[AND m.dept_name = {{dept}}]]
  [[AND m.gender = {{gender}}]]
)
SELECT COUNT(*) AS `Сотрудников` FROM p WHERE is_active = 1;

-- Средняя зарплата сейчас
WITH p AS (
  SELECT * FROM {{#168}} AS m
  WHERE 1 = 1
  [[AND m.dept_name = {{dept}}]]
  [[AND m.gender = {{gender}}]]
)
SELECT ROUND(AVG(s.salary)) AS `Средняя зарплата`
FROM p JOIN employees_full.salaries s ON s.emp_no = p.emp_no
WHERE p.is_active = 1 AND s.to_date = '9999-01-01';

-- Доля женщин сейчас
WITH p AS (
  SELECT * FROM {{#168}} AS m
  WHERE 1 = 1
  [[AND m.dept_name = {{dept}}]]
  [[AND m.gender = {{gender}}]]
)
SELECT AVG(gender = 'Женщины') AS `Доля женщин` FROM p WHERE is_active = 1;

-- Средний стаж сейчас, лет
WITH p AS (
  SELECT * FROM {{#168}} AS m
  WHERE 1 = 1
  [[AND m.dept_name = {{dept}}]]
  [[AND m.gender = {{gender}}]]
)
SELECT ROUND(AVG(DATEDIFF('2002-08-01', start_date)) / 365.25, 1) AS `Средний стаж`
FROM p WHERE is_active = 1;

-- Численность на конец года, приход и уход
WITH p AS (
  SELECT * FROM {{#168}} AS m
  WHERE 1 = 1
  [[AND m.dept_name = {{dept}}]]
  [[AND m.gender = {{gender}}]]
)
, ev AS (
  SELECT YEAR(start_date) AS y, 1 AS came, 0 AS gone FROM p
  UNION ALL
  SELECT YEAR(end_date), 0, 1 FROM p WHERE end_date IS NOT NULL
), yr AS (
  SELECT y, SUM(came) AS came, SUM(gone) AS gone,
         SUM(SUM(came) - SUM(gone)) OVER (ORDER BY y) AS headcount
  FROM ev GROUP BY y
)
SELECT CAST(y AS CHAR) AS `Год`, headcount AS `Численность`, came AS `Начали работать`, gone AS `Ушли`
FROM yr WHERE y <= 2001 ORDER BY y;

-- Сотрудники по отделам
WITH p AS (
  SELECT * FROM {{#168}} AS m
  WHERE 1 = 1
  [[AND m.dept_name = {{dept}}]]
  [[AND m.gender = {{gender}}]]
)
SELECT dept_name AS `Отдел`, COUNT(*) AS `Сотрудников`
FROM p WHERE is_active = 1
GROUP BY dept_name ORDER BY COUNT(*) DESC;

-- Сотрудники по должностям
WITH p AS (
  SELECT * FROM {{#168}} AS m
  WHERE 1 = 1
  [[AND m.dept_name = {{dept}}]]
  [[AND m.gender = {{gender}}]]
)
SELECT t.title AS `Должность`, COUNT(*) AS `Сотрудников`
FROM p JOIN employees_full.titles t ON t.emp_no = p.emp_no AND t.to_date = '9999-01-01'
WHERE p.is_active = 1
GROUP BY t.title ORDER BY COUNT(*) DESC;

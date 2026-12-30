-- Вкладка «Зарплаты»
-- {{#168}} в запросах: ссылка Metabase на модель из 00_model.sql.
-- [[...]]: необязательные фильтры дашборда «Отдел» и «Пол».

-- Средняя зарплата: последний полный год
WITH p AS (
  SELECT * FROM {{#168}} AS m
  WHERE 1 = 1
  [[AND m.dept_name = {{dept}}]]
  [[AND m.gender = {{gender}}]]
)
SELECT CAST(CONCAT(YEAR(s.from_date), '-01-01') AS DATE) AS `Год`, ROUND(AVG(s.salary)) AS `Средняя зарплата`
FROM p JOIN employees_full.salaries s ON s.emp_no = p.emp_no
WHERE s.from_date < '2002-01-01'
GROUP BY 1 ORDER BY 1;

-- Медианная зарплата сейчас
WITH p AS (
  SELECT * FROM {{#168}} AS m
  WHERE 1 = 1
  [[AND m.dept_name = {{dept}}]]
  [[AND m.gender = {{gender}}]]
)
, r AS (
  SELECT s.salary, ROW_NUMBER() OVER (ORDER BY s.salary) AS n, COUNT(*) OVER () AS c
  FROM p JOIN employees_full.salaries s ON s.emp_no = p.emp_no
  WHERE p.is_active = 1 AND s.to_date = '9999-01-01'
)
SELECT ROUND(AVG(salary)) AS `Медиана` FROM r WHERE n IN (FLOOR((c + 1) / 2), CEIL((c + 1) / 2));

-- Максимальная зарплата сейчас
WITH p AS (
  SELECT * FROM {{#168}} AS m
  WHERE 1 = 1
  [[AND m.dept_name = {{dept}}]]
  [[AND m.gender = {{gender}}]]
)
SELECT MAX(s.salary) AS `Максимальная зарплата`
FROM p JOIN employees_full.salaries s ON s.emp_no = p.emp_no
WHERE p.is_active = 1 AND s.to_date = '9999-01-01';

-- Средняя зарплата по отделам
WITH p AS (
  SELECT * FROM {{#168}} AS m
  WHERE 1 = 1
  [[AND m.dept_name = {{dept}}]]
  [[AND m.gender = {{gender}}]]
)
SELECT p.dept_name AS `Отдел`, ROUND(AVG(s.salary)) AS `Средняя зарплата`
FROM p JOIN employees_full.salaries s ON s.emp_no = p.emp_no
WHERE p.is_active = 1 AND s.to_date = '9999-01-01'
GROUP BY p.dept_name ORDER BY AVG(s.salary) DESC;

-- Распределение зарплат, тыс.
WITH p AS (
  SELECT * FROM {{#168}} AS m
  WHERE 1 = 1
  [[AND m.dept_name = {{dept}}]]
  [[AND m.gender = {{gender}}]]
)
SELECT CONCAT(FLOOR(s.salary / 10000) * 10, '–', FLOOR(s.salary / 10000) * 10 + 10) AS `Зарплата, тыс.`, COUNT(*) AS `Сотрудников`
FROM p JOIN employees_full.salaries s ON s.emp_no = p.emp_no
WHERE p.is_active = 1 AND s.to_date = '9999-01-01'
GROUP BY 1, FLOOR(s.salary / 10000) ORDER BY FLOOR(s.salary / 10000);

-- Разброс зарплат по отделам
WITH p AS (
  SELECT * FROM {{#168}} AS m
  WHERE 1 = 1
  [[AND m.dept_name = {{dept}}]]
  [[AND m.gender = {{gender}}]]
), s AS (
  SELECT p.dept_name, s.salary,
         ROW_NUMBER() OVER (PARTITION BY p.dept_name ORDER BY s.salary) - 1 AS n,
         COUNT(*) OVER (PARTITION BY p.dept_name) - 1 AS last_n
  FROM p JOIN employees_full.salaries s ON s.emp_no = p.emp_no
  WHERE p.is_active = 1 AND s.to_date = '9999-01-01'
)
-- 201 точка на отдел: значения через каждые 0,5% упорядоченного списка
SELECT dept_name AS `Отдел`, salary AS `Зарплата`
FROM s
WHERE n = 0 OR FLOOR(n * 200 / last_n) > FLOOR((n - 1) * 200 / last_n)
ORDER BY dept_name, salary;

-- Средняя зарплата по годам
WITH p AS (
  SELECT * FROM {{#168}} AS m
  WHERE 1 = 1
  [[AND m.dept_name = {{dept}}]]
  [[AND m.gender = {{gender}}]]
)
SELECT CAST(YEAR(s.from_date) AS CHAR) AS `Год`, p.gender AS `Пол`, ROUND(AVG(s.salary)) AS `Средняя зарплата`
FROM p JOIN employees_full.salaries s ON s.emp_no = p.emp_no
WHERE s.from_date < '2002-01-01'
GROUP BY 1, 2 ORDER BY 1, 2;

-- Средняя зарплата мужчин и женщин по отделам
WITH p AS (
  SELECT * FROM {{#168}} AS m
  WHERE 1 = 1
  [[AND m.dept_name = {{dept}}]]
  [[AND m.gender = {{gender}}]]
)
SELECT p.dept_name AS `Отдел`, p.gender AS `Пол`, ROUND(AVG(s.salary)) AS `Средняя зарплата`
FROM p JOIN employees_full.salaries s ON s.emp_no = p.emp_no
WHERE p.is_active = 1 AND s.to_date = '9999-01-01'
GROUP BY 1, 2 ORDER BY 1, 2;

-- Зарплата по должностям
WITH p AS (
  SELECT * FROM {{#168}} AS m
  WHERE 1 = 1
  [[AND m.dept_name = {{dept}}]]
  [[AND m.gender = {{gender}}]]
)
SELECT t.title AS `Должность`, COUNT(*) AS `Сотрудников`,
       ROUND(AVG(s.salary)) AS `Средняя зарплата`,
       ROUND(AVG(CASE WHEN p.gender = 'Мужчины' THEN s.salary END)) AS `Мужчины`,
       ROUND(AVG(CASE WHEN p.gender = 'Женщины' THEN s.salary END)) AS `Женщины`,
       AVG(CASE WHEN p.gender = 'Женщины' THEN s.salary END) / AVG(CASE WHEN p.gender = 'Мужчины' THEN s.salary END) - 1 AS `Разница`
FROM p JOIN employees_full.salaries s ON s.emp_no = p.emp_no
JOIN employees_full.titles t ON t.emp_no = p.emp_no AND t.to_date = '9999-01-01'
WHERE p.is_active = 1 AND s.to_date = '9999-01-01'
GROUP BY t.title ORDER BY AVG(s.salary) DESC;

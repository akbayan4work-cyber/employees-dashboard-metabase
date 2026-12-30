-- Вкладка «Карьера»
-- {{#168}} в запросах: ссылка Metabase на модель из 00_model.sql.
-- [[...]]: необязательные фильтры дашборда «Отдел» и «Пол».

-- Карьерный путь: первая должность, последняя должность, итог
WITH p AS (
  SELECT * FROM {{#168}} AS m
  WHERE 1 = 1
  [[AND m.dept_name = {{dept}}]]
  [[AND m.gender = {{gender}}]]
), t AS (
  SELECT emp_no,
         FIRST_VALUE(title) OVER w AS first_title,
         FIRST_VALUE(title) OVER (PARTITION BY emp_no ORDER BY to_date DESC, from_date DESC) AS last_title,
         ROW_NUMBER() OVER w AS rn
  FROM employees_full.titles
  WINDOW w AS (PARTITION BY emp_no ORDER BY from_date, to_date)
), c AS (
  SELECT t.first_title, t.last_title, p.is_active
  FROM p JOIN t ON t.emp_no = p.emp_no AND t.rn = 1
)
SELECT CONCAT('Старт: ', first_title) AS `Откуда`, last_title AS `Куда`, COUNT(*) AS `Сотрудников`
FROM c GROUP BY 1, 2 HAVING COUNT(*) >= 10
UNION ALL
SELECT last_title, CASE WHEN is_active = 1 THEN 'Работают' ELSE 'Ушли' END, COUNT(*)
FROM c GROUP BY 1, 2 HAVING COUNT(*) >= 10;

-- Сколько остаётся со временем
WITH p AS (
  SELECT * FROM {{#168}} AS m
  WHERE 1 = 1
  [[AND m.dept_name = {{dept}}]]
  [[AND m.gender = {{gender}}]]
), c AS (
  SELECT DATEDIFF(COALESCE(end_date, '2002-08-01'), start_date) / 365.25 AS yrs
  FROM p WHERE start_date <= '1992-08-01'
)
SELECT 'Начали' AS `Этап`, COUNT(*) AS `Сотрудников` FROM c
UNION ALL SELECT '1 год и больше', SUM(yrs >= 1) FROM c
UNION ALL SELECT '3 года и больше', SUM(yrs >= 3) FROM c
UNION ALL SELECT '5 лет и больше', SUM(yrs >= 5) FROM c
UNION ALL SELECT '9 лет и больше', SUM(yrs >= 9) FROM c;

-- Сменили должность хотя бы раз
WITH p AS (
  SELECT * FROM {{#168}} AS m
  WHERE 1 = 1
  [[AND m.dept_name = {{dept}}]]
  [[AND m.gender = {{gender}}]]
), t AS (
  SELECT emp_no, COUNT(*) AS n FROM employees_full.titles GROUP BY emp_no
)
SELECT AVG(t.n > 1) AS `Доля` FROM p JOIN t ON t.emp_no = p.emp_no;

-- Переходы между отделами
WITH p AS (
  SELECT * FROM {{#168}} AS m
  WHERE 1 = 1
  [[AND m.dept_name = {{dept}}]]
  [[AND m.gender = {{gender}}]]
), h AS (
  SELECT emp_no, dept_no,
         LEAD(dept_no) OVER (PARTITION BY emp_no ORDER BY from_date, to_date) AS next_dept
  FROM employees_full.dept_emp
)
SELECT CONCAT('Из ', a.dept_name) AS `Откуда`, CONCAT('В ', b.dept_name) AS `Куда`, COUNT(*) AS `Сотрудников`
FROM p
JOIN h ON h.emp_no = p.emp_no AND h.next_dept IS NOT NULL
JOIN employees_full.departments a ON a.dept_no = h.dept_no
JOIN employees_full.departments b ON b.dept_no = h.next_dept
GROUP BY 1, 2 HAVING COUNT(*) >= 10 ORDER BY 3 DESC;

-- Модель Metabase: одна строка на сотрудника

-- Сотрудники: начало, конец работы и отдел
WITH h AS (
  SELECT emp_no, dept_no, to_date,
         MIN(from_date) OVER (PARTITION BY emp_no) AS start_date,
         ROW_NUMBER() OVER (PARTITION BY emp_no ORDER BY to_date DESC, from_date DESC) AS rn
  FROM employees_full.dept_emp
)
SELECT e.emp_no,
       CASE e.gender WHEN 'F' THEN 'Женщины' ELSE 'Мужчины' END AS gender,
       d.dept_name,
       h.start_date,
       NULLIF(h.to_date, '9999-01-01') AS end_date,
       h.to_date = '9999-01-01' AS is_active
FROM h
JOIN employees_full.employees e ON e.emp_no = h.emp_no
JOIN employees_full.departments d ON d.dept_no = h.dept_no
WHERE h.rn = 1;

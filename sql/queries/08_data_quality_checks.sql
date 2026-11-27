-- Q8: Data-quality checks. Each query should return no rows unless an issue exists.

-- 1. Active employees without a salary effective today.
SELECT
    e.employee_id,
    e.first_name || ' ' || e.last_name AS employee_name,
    e.email
FROM hr.employees AS e
WHERE (e.termination_date IS NULL OR e.termination_date > CURRENT_DATE)
  AND NOT EXISTS (
      SELECT 1
      FROM hr.salaries AS s
      WHERE s.employee_id = e.employee_id
        AND s.effective_start <= CURRENT_DATE
        AND (s.effective_end IS NULL OR CURRENT_DATE < s.effective_end)
  );

-- 2. Overlapping salary-effective periods for the same employee.
-- Salary periods are interpreted as [effective_start, effective_end).
SELECT
    e.employee_id,
    e.first_name || ' ' || e.last_name AS employee_name,
    s1.salary_id AS salary_record_1,
    s2.salary_id AS salary_record_2,
    s1.effective_start AS record_1_start,
    s1.effective_end AS record_1_end,
    s2.effective_start AS record_2_start,
    s2.effective_end AS record_2_end
FROM hr.salaries AS s1
JOIN hr.salaries AS s2
  ON s2.employee_id = s1.employee_id
 AND s2.salary_id > s1.salary_id
 AND daterange(s1.effective_start, s1.effective_end, '[)')
     && daterange(s2.effective_start, s2.effective_end, '[)')
JOIN hr.employees AS e
  ON e.employee_id = s1.employee_id;

-- 3. Salary rows whose end date occurs on or before the start date (also protected by a CHECK).
SELECT salary_id, employee_id, effective_start, effective_end
FROM hr.salaries
WHERE effective_end IS NOT NULL
  AND effective_end <= effective_start;

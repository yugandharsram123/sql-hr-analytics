-- Q7: Classify active employees by salary band and compare them with their department.
-- The correlated subquery calculates the average current salary for the employee's department.

SELECT
    c.department_name,
    c.team_name,
    c.employee_name,
    c.annual_salary,
    CASE
        WHEN c.annual_salary >= 2500000 THEN '2.5M+ INR'
        WHEN c.annual_salary >= 1800000 THEN '1.8M–2.49M INR'
        WHEN c.annual_salary >= 1400000 THEN '1.4M–1.79M INR'
        ELSE 'Below 1.4M INR'
    END AS salary_band,
    ROUND((
        SELECT AVG(c2.annual_salary)
        FROM hr.v_current_employee_compensation AS c2
        WHERE c2.department_id = c.department_id
    ), 2) AS department_average_salary,
    CASE
        WHEN c.annual_salary > (
            SELECT AVG(c3.annual_salary)
            FROM hr.v_current_employee_compensation AS c3
            WHERE c3.department_id = c.department_id
        ) THEN 'ABOVE AVERAGE'
        WHEN c.annual_salary < (
            SELECT AVG(c4.annual_salary)
            FROM hr.v_current_employee_compensation AS c4
            WHERE c4.department_id = c.department_id
        ) THEN 'BELOW AVERAGE'
        ELSE 'AT AVERAGE'
    END AS department_comparison
FROM hr.v_current_employee_compensation AS c
ORDER BY c.department_name, c.annual_salary DESC;

-- Q1: Show the top three distinct salary tiers in each department.
-- RANK leaves gaps after ties; DENSE_RANK does not.
-- The final filter uses DENSE_RANK <= 3, so tied employees are all retained.

WITH ranked_compensation AS (
    SELECT
        department_name,
        team_name,
        employee_id,
        employee_name,
        job_title,
        annual_salary,
        currency_code,
        RANK() OVER (
            PARTITION BY department_id
            ORDER BY annual_salary DESC
        ) AS salary_rank,
        DENSE_RANK() OVER (
            PARTITION BY department_id
            ORDER BY annual_salary DESC
        ) AS salary_dense_rank
    FROM hr.v_current_employee_compensation
)
SELECT
    department_name,
    team_name,
    employee_name,
    job_title,
    annual_salary,
    currency_code,
    salary_rank,
    salary_dense_rank
FROM ranked_compensation
WHERE salary_dense_rank <= 3
ORDER BY department_name, salary_dense_rank, employee_name;

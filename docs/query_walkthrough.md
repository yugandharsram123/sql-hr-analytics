# Query walkthrough

This guide explains the analytical logic in the SQL files. Execute the SQL itself from `sql/queries/`; this document is a companion explanation.

## 1. Top earners per department

`01_top_3_earners_per_department.sql` reads the current-compensation view, partitions employees by department, and ranks salary descending. `RANK()` gives tied values the same rank and leaves a gap after the tie. `DENSE_RANK()` also gives ties the same rank but does not leave a gap. Filtering on `salary_dense_rank <= 3` returns the top three distinct salary tiers, including all employees tied at those tiers.

## 2. Salary gap to the department average

`02_salary_gap_vs_department_average.sql` uses `AVG(annual_salary) OVER (PARTITION BY department_id)` to place the department average beside each employee row. It then calculates the absolute gap and percentage gap. `CASE` labels each employee as above, below, or at the department average.

## 3. Month-over-month headcount

`03_month_over_month_headcount.sql` generates 12 monthly snapshots. Employees count toward a snapshot when they have joined by the snapshot date and the snapshot date is on or before their final employed day. The `LAG()` value is the previous month's headcount; subtracting it from the current value gives the absolute change. The percentage change is null when the prior headcount is zero.

## 4. Attrition by team

`04_attrition_by_team.sql` counts employees whose termination date falls in the current calendar year-to-date. It calculates average team headcount from monthly snapshots and divides leavers by that average. This is an intentionally simple operational metric, not an audited HR-regulatory definition. In this compact model, team transfers are not historically tracked, so historical leavers are grouped under the team currently stored on their employee record.

## 5. Attendance

`05_attendance_summary.sql` queries the monthly attendance view. Present and remote days count as attended. Absent days are included in the attendance-rate denominator, while approved leave is excluded. The query uses `CASE` to assign an easy-to-scan attendance flag.

## 6. Salary-history analysis

`06_salary_history_lag_lead.sql` orders salary records chronologically for each employee. `ROW_NUMBER()` numbers an employee's salary records, `LAG()` returns the previous salary, and `LEAD()` returns the next salary. The salary change is current annual salary minus previous annual salary.

## 7. Salary band and correlated subquery

`07_employee_classification_case_subquery.sql` uses `CASE` to assign salary bands. Its correlated subqueries calculate the current average salary for the department associated with the outer employee row.

## 8. Data-quality checks

`08_data_quality_checks.sql` uses `NOT EXISTS` to find active employees without a salary effective today and PostgreSQL `daterange` overlap logic to find overlapping salary periods. The third check is redundant with the table constraint but demonstrates how a business-rule audit can be expressed as a query.

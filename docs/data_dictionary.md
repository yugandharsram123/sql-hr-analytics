# Data dictionary

All tables are in the PostgreSQL schema `hr`. Primary keys are generated identity values. Timestamps are recorded by default when rows are created.

## `hr.departments`

| Column | Type | Description |
|---|---|---|
| `department_id` | `BIGINT` | Primary key. |
| `department_name` | `VARCHAR(80)` | Required, unique department name. |
| `cost_center` | `VARCHAR(20)` | Required, unique cost-center code. |
| `created_at` | `TIMESTAMPTZ` | Row creation timestamp. |

## `hr.teams`

| Column | Type | Description |
|---|---|---|
| `team_id` | `BIGINT` | Primary key. |
| `department_id` | `BIGINT` | Foreign key to `departments`. |
| `team_name` | `VARCHAR(80)` | Team name, unique within its department. |
| `created_at` | `TIMESTAMPTZ` | Row creation timestamp. |

## `hr.employees`

| Column | Type | Description |
|---|---|---|
| `employee_id` | `BIGINT` | Primary key. |
| `team_id` | `BIGINT` | Foreign key to the employee's currently recorded team. |
| `manager_id` | `BIGINT` | Nullable self-reference to the employee's manager. |
| `first_name`, `last_name` | `VARCHAR(60)` | Employee name. |
| `email` | `VARCHAR(254)` | Required unique email; sample addresses use `example.com`. |
| `job_title` | `VARCHAR(100)` | Job title. |
| `hire_date` | `DATE` | Employment start date. |
| `termination_date` | `DATE` | Nullable final employed day; null means no recorded termination. The final employed day is included in active headcount. |
| `created_at` | `TIMESTAMPTZ` | Row creation timestamp. |

## `hr.salaries`

| Column | Type | Description |
|---|---|---|
| `salary_id` | `BIGINT` | Primary key. |
| `employee_id` | `BIGINT` | Foreign key to `employees`. |
| `annual_salary` | `NUMERIC(14,2)` | Annual gross compensation amount. |
| `currency_code` | `CHAR(3)` | ISO-style currency code; sample data uses `INR`. |
| `effective_start` | `DATE` | Inclusive start of salary validity. |
| `effective_end` | `DATE` | Exclusive end of salary validity; null means open-ended. |
| `created_at` | `TIMESTAMPTZ` | Row creation timestamp. |

A uniqueness rule prevents two salary records for the same employee from having the same `effective_start`. The data-quality query separately checks for overlapping effective periods.

## `hr.attendance`

| Column | Type | Description |
|---|---|---|
| `attendance_id` | `BIGINT` | Primary key. |
| `employee_id` | `BIGINT` | Foreign key to `employees`. |
| `attendance_date` | `DATE` | Calendar date for the attendance entry. |
| `attendance_status` | `VARCHAR(10)` | One of `PRESENT`, `REMOTE`, `ABSENT`, or `LEAVE`. |
| `hours_worked` | `NUMERIC(4,2)` | 0–24 hours; present/remote entries require positive hours, absent/leave entries require zero. |
| `created_at` | `TIMESTAMPTZ` | Row creation timestamp. |

The unique constraint on `(employee_id, attendance_date)` allows at most one status row per employee per day.

## Views

| View | Grain | Purpose |
|---|---|---|
| `hr.v_employee_directory` | One row per employee | Employee/team/department/manager lookup and derived active/terminated status. |
| `hr.v_current_employee_compensation` | One row per active employee with salary effective today | Current compensation reporting. |
| `hr.v_department_headcount` | One row per department | All-time, active, and former employee counts. |
| `hr.v_monthly_attendance_summary` | One row per employee per month with attendance rows | Monthly attendance counts, rate, and hours. |

# SQL-Based Employee & HR Analytics System

A small, portfolio-ready **PostgreSQL** relational database for employee, department, team, salary-history, and attendance analytics. All business analysis is implemented in SQL—no application code or external analytics package is required.

## Project objectives

- Model core HR data with relational tables, primary keys, foreign keys, uniqueness rules, and check constraints.
- Keep salary history so compensation can be analysed as of a date, rather than storing only one mutable salary value.
- Answer common HR questions with joins, subqueries, `CASE`, aggregate functions, CTEs, and window functions.
- Publish reusable reporting views for employee compensation, department headcount, and attendance.

## Technology

- PostgreSQL 14 or newer
- `psql` (command-line client) or pgAdmin 4
- No extensions or non-SQL runtime dependencies

## Repository layout

```text
hr-analytics-sql-project/
├── README.md
├── project.json
├── .gitignore
├── .gitattributes
├── sql/
│   ├── 01_schema.sql
│   ├── 02_seed_data.sql
│   ├── 03_reporting_views.sql
│   └── queries/
│       ├── 01_top_3_earners_per_department.sql
│       ├── 02_salary_gap_vs_department_average.sql
│       ├── 03_month_over_month_headcount.sql
│       ├── 04_attrition_by_team.sql
│       ├── 05_attendance_summary.sql
│       ├── 06_salary_history_lag_lead.sql
│       ├── 07_employee_classification_case_subquery.sql
│       └── 08_data_quality_checks.sql
└── docs/
    ├── data_dictionary.md
    └── query_walkthrough.md
```

## Data model

```mermaid
erDiagram
    DEPARTMENTS ||--o{ TEAMS : contains
    TEAMS ||--o{ EMPLOYEES : assigns
    EMPLOYEES ||--o{ SALARIES : earns
    EMPLOYEES ||--o{ ATTENDANCE : records
    EMPLOYEES ||--o{ EMPLOYEES : manages

    DEPARTMENTS {
        bigint department_id PK
        varchar department_name UK
        varchar cost_center UK
    }
    TEAMS {
        bigint team_id PK
        bigint department_id FK
        varchar team_name
    }
    EMPLOYEES {
        bigint employee_id PK
        bigint team_id FK
        bigint manager_id FK
        varchar email UK
        date hire_date
        date termination_date
    }
    SALARIES {
        bigint salary_id PK
        bigint employee_id FK
        numeric annual_salary
        char currency_code
        date effective_start
        date effective_end
    }
    ATTENDANCE {
        bigint attendance_id PK
        bigint employee_id FK
        date attendance_date
        varchar attendance_status
        numeric hours_worked
    }
```

### Main relationships

- One department has many teams.
- One team has many employees; each employee belongs to one team.
- One employee can have multiple salary records over time.
- One employee can have multiple attendance records, with at most one record per day.
- `manager_id` is a self-referencing employee foreign key and may be null for top-level employees.

## Set up the database

### Option A — `psql` (recommended)

1. Install PostgreSQL 14+ and make sure the PostgreSQL service is running.
2. Open a terminal in the project folder.
3. Create an empty database:

   ```bash
   createdb hr_analytics
   ```

   On systems where `createdb` is not on your PATH, create a database named `hr_analytics` using pgAdmin or run `CREATE DATABASE hr_analytics;` while connected to a different database.

4. Run the scripts **in this order**:

   ```bash
   psql -d hr_analytics -v ON_ERROR_STOP=1 -f sql/01_schema.sql
   psql -d hr_analytics -v ON_ERROR_STOP=1 -f sql/02_seed_data.sql
   psql -d hr_analytics -v ON_ERROR_STOP=1 -f sql/03_reporting_views.sql
   ```

5. Run an example business query:

   ```bash
   psql -d hr_analytics -f sql/queries/01_top_3_earners_per_department.sql
   ```

   Replace the query filename to run another report.

If your PostgreSQL server requires a username or host, add `-U your_user -h your_host` to the `psql` command. Do not commit passwords or connection strings to GitHub.

### Option B — pgAdmin 4

1. Connect to your PostgreSQL server and create a database named `hr_analytics`.
2. Select that database, open **Tools → Query Tool**, and open `sql/01_schema.sql`.
3. Execute the file. Repeat for `sql/02_seed_data.sql`, then `sql/03_reporting_views.sql`.
4. Open and execute individual files in `sql/queries/` to run the reports.

> Run the schema, seed, and view scripts in that order. The SQL files create objects in the `hr` schema.

## Business questions covered

| File | Business question | SQL techniques |
|---|---|---|
| `01_top_3_earners_per_department.sql` | Who are the top three salary tiers in each department? | Joins, `RANK`, `DENSE_RANK` |
| `02_salary_gap_vs_department_average.sql` | How far is each employee's salary above or below the department average? | CTE, window `AVG`, `CASE`, arithmetic |
| `03_month_over_month_headcount.sql` | How has department headcount changed month over month? | `generate_series`, aggregation, `LAG` |
| `04_attrition_by_team.sql` | What are the year-to-date leavers and attrition rates by team? | CTEs, joins, subqueries/aggregations, `CASE` |
| `05_attendance_summary.sql` | What are the monthly attendance totals and rates? | Reporting view, `CASE`, aggregates |
| `06_salary_history_lag_lead.sql` | How has each employee's salary changed over time? | `ROW_NUMBER`, `LAG`, `LEAD` |
| `07_employee_classification_case_subquery.sql` | How can employees be grouped by salary band and compared with their department? | Correlated subquery, `CASE`, joins |
| `08_data_quality_checks.sql` | Are active employees missing a current salary, or do salary periods overlap? | `LEFT JOIN`, `NOT EXISTS`, date ranges |

## Reporting views

Created by `sql/03_reporting_views.sql`:

- `hr.v_employee_directory` — employee, manager, team, department, and derived employment status.
- `hr.v_current_employee_compensation` — active employees with their salary effective today.
- `hr.v_department_headcount` — total, active, and former employee counts by department.
- `hr.v_monthly_attendance_summary` — employee-level monthly attendance totals and attendance rate.

Example:

```sql
SELECT *
FROM hr.v_department_headcount
ORDER BY department_name;
```

## Important assumptions

1. **Salary effective dates use a half-open interval:** `effective_start` is inclusive and `effective_end` is exclusive. A null end date means the record is open-ended. For example, a salary with an end date of `2026-01-01` is not effective on `2026-01-01`. For an employee whose final employed day is `2026-06-15`, the salary end date is `2026-06-16` so that the salary remains effective through the final day.
2. `annual_salary` is an annual gross amount. Sample records use `INR` and are synthetic; they do not describe real people or market compensation.
3. An employee is considered active on a snapshot date when `hire_date <= snapshot_date` and `termination_date` is null or on/after the snapshot date. In this project, `termination_date` is the employee's final employed day.
4. The attrition report uses the employee's recorded team and the current calendar year-to-date. Because this compact model does not track historical team transfers, a former employee is attributed to the team currently recorded on their employee row.
5. Monthly headcount change is calculated from month-end active headcount snapshots for the most recent 12 months. The current month uses today's date as its snapshot date.
6. Attendance rate is `(Present + Remote) / (Present + Remote + Absent)`. Leave days are excluded from the denominator. Holidays are not included in this small sample dataset.
7. The sample data is intentionally small and fictional so query results are easy to inspect. Add more records to explore larger reporting volumes.

## Suggested portfolio walkthrough

1. Show the ER diagram and explain the foreign-key relationships.
2. Run the top-earners query and point out how `RANK` differs from `DENSE_RANK` when salary values tie.
3. Explain the salary-history table and how `LAG`/`LEAD` reveal changes across effective dates.
4. Run the month-over-month headcount report and explain the `LAG` calculation.
5. Compare department and team metrics using the reporting views and attrition query.

## GitHub upload

### Upload through the GitHub website

1. Sign in at [github.com](https://github.com/).
2. Select **New repository** (or use the **+** menu → **New repository**).
3. Enter a repository name such as `sql-hr-analytics`, add a description, choose **Public** or **Private**, and select **Create repository**. Do not initialize it with a README because this project already contains one.
4. Extract the ZIP file on your computer.
5. In the new GitHub repository, choose **Add file → Upload files**.
6. Drag the extracted project files and folders into the upload area. Upload the contents of `hr-analytics-sql-project` (so `README.md` and `sql/` appear at the repository root), not the ZIP file itself.
7. Enter a commit message such as `Add SQL-based HR analytics project`, then select **Commit changes**.
8. Refresh the repository page. Confirm the README, `sql/`, and `docs/` folders are visible.

### Upload using Git (command line)

After extracting the ZIP, open a terminal in the extracted `hr-analytics-sql-project` folder. Create an empty repository on GitHub first, then run:

```bash
git init
git add .
git commit -m "Add SQL-based HR analytics project"
git branch -M main
git remote add origin https://github.com/YOUR-USERNAME/sql-hr-analytics.git
git push -u origin main
```

Replace `YOUR-USERNAME` with your GitHub username and adjust the repository name if you chose a different one. GitHub may ask you to authenticate through your browser or a credential manager. Do not put a password, personal access token, or database credential directly into the remote URL or project files.

### Before making the repository public

- Confirm the project contains only fictional sample data.
- Check that no `.env` file, password, access token, or real employee information has been added.
- Confirm the SQL scripts are in the documented execution order.
- Add a short repository description and topics such as `sql`, `postgresql`, `data-analytics`, and `hr-analytics`.

## Troubleshooting

- **`psql: command not found`** — install the PostgreSQL command-line tools or use pgAdmin.
- **`database "hr_analytics" does not exist`** — create the database before executing the scripts.
- **`relation ... does not exist`** — check that the schema and seed scripts were run in order and against the same database.
- **Permission denied** — connect with a PostgreSQL role that has permission to create schemas and tables in the target database.
- **Git asks for authentication** — complete GitHub's browser/credential-manager sign-in flow; do not commit credentials.


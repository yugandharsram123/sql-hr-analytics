-- Synthetic sample data for the HR analytics project.
-- Safe to re-run: natural keys and ON CONFLICT clauses prevent duplicate seed rows.

INSERT INTO hr.departments (department_name, cost_center)
VALUES
    ('Engineering', 'ENG-100'),
    ('Sales',       'SAL-200'),
    ('People',      'PPL-300'),
    ('Finance',     'FIN-400')
ON CONFLICT (department_name) DO NOTHING;

INSERT INTO hr.teams (department_id, team_name)
SELECT d.department_id, v.team_name
FROM (VALUES
    ('Engineering', 'Platform'),
    ('Engineering', 'Product'),
    ('Engineering', 'Data'),
    ('Sales',       'Enterprise'),
    ('Sales',       'SMB'),
    ('People',      'Talent Acquisition'),
    ('People',      'People Operations'),
    ('Finance',     'Accounting'),
    ('Finance',     'FP&A')
) AS v(department_name, team_name)
JOIN hr.departments AS d
  ON d.department_name = v.department_name
ON CONFLICT (department_id, team_name) DO NOTHING;

INSERT INTO hr.employees (
    team_id, first_name, last_name, email, job_title, hire_date, termination_date
)
SELECT
    t.team_id,
    v.first_name,
    v.last_name,
    v.email,
    v.job_title,
    v.hire_date::date,
    v.termination_date::date
FROM (VALUES
    ('Engineering', 'Platform', 'Vikram', 'Rao',       'vikram.rao@example.com',       'Staff Engineer',       '2020-07-01', NULL),
    ('Engineering', 'Platform', 'Asha',   'Patel',     'asha.patel@example.com',       'Engineering Manager',  '2021-04-12', NULL),
    ('Engineering', 'Platform', 'Neha',   'Iyer',      'neha.iyer@example.com',        'Software Engineer',    '2023-02-20', NULL),
    ('Engineering', 'Platform', 'Kabir',  'Shah',      'kabir.shah@example.com',       'QA Engineer',          '2022-09-10', '2026-06-15'),
    ('Engineering', 'Product',  'Mira',   'Sen',       'mira.sen@example.com',         'Product Manager',      '2019-11-01', NULL),
    ('Engineering', 'Product',  'Aarav',  'Mehta',     'aarav.mehta@example.com',      'Product Analyst',      '2022-06-10', NULL),
    ('Engineering', 'Product',  'Riya',   'Das',       'riya.das@example.com',         'UX Designer',          '2024-01-15', '2026-09-30'),
    ('Engineering', 'Data',     'Dev',    'Khanna',    'dev.khanna@example.com',       'Data Engineering Lead', '2021-08-05', NULL),
    ('Engineering', 'Data',     'Tara',   'Bose',      'tara.bose@example.com',        'Data Analyst',         '2023-07-17', NULL),
    ('Sales',       'Enterprise','Ishaan','Kapoor',    'ishaan.kapoor@example.com',    'Sales Director',       '2020-03-02', NULL),
    ('Sales',       'Enterprise','Sara', 'Thomas',     'sara.thomas@example.com',      'Account Executive',    '2022-10-24', '2026-03-31'),
    ('Sales',       'SMB',       'Rahul', 'Nair',      'rahul.nair@example.com',       'Sales Manager',        '2021-09-13', NULL),
    ('Sales',       'SMB',       'Emma',  'Wilson',    'emma.wilson@example.com',      'Account Executive',    '2024-05-06', NULL),
    ('People',      'Talent Acquisition', 'Pooja', 'Menon', 'pooja.menon@example.com', 'Talent Lead',          '2020-02-18', NULL),
    ('People',      'Talent Acquisition', 'Arjun', 'Fernandes', 'arjun.fernandes@example.com', 'Recruiter',   '2023-04-03', NULL),
    ('People',      'People Operations', 'Leela', 'Roy', 'leela.roy@example.com',      'People Operations Partner', '2022-12-12', NULL),
    ('Finance',     'Accounting', 'Karan', 'Gupta',    'karan.gupta@example.com',      'Finance Controller',  '2019-06-24', NULL),
    ('Finance',     'Accounting', 'Maya',  'Joseph',   'maya.joseph@example.com',      'Accountant',           '2022-11-14', NULL),
    ('Finance',     'FP&A',       'Nikhil','Verma',    'nikhil.verma@example.com',     'FP&A Analyst',         '2021-12-01', NULL)
) AS v(department_name, team_name, first_name, last_name, email, job_title, hire_date, termination_date)
JOIN hr.departments AS d
  ON d.department_name = v.department_name
JOIN hr.teams AS t
  ON t.department_id = d.department_id
 AND t.team_name = v.team_name
ON CONFLICT (email) DO NOTHING;

-- Set reporting lines after all employees have been inserted.
UPDATE hr.employees AS e
SET manager_id = m.employee_id
FROM hr.employees AS m
WHERE e.email IN (
    'asha.patel@example.com', 'mira.sen@example.com', 'dev.khanna@example.com'
)
  AND m.email = 'vikram.rao@example.com';

UPDATE hr.employees AS e
SET manager_id = m.employee_id
FROM hr.employees AS m
WHERE e.email IN (
    'neha.iyer@example.com', 'kabir.shah@example.com'
)
  AND m.email = 'asha.patel@example.com';

UPDATE hr.employees AS e
SET manager_id = m.employee_id
FROM hr.employees AS m
WHERE e.email IN (
    'aarav.mehta@example.com', 'riya.das@example.com'
)
  AND m.email = 'mira.sen@example.com';

UPDATE hr.employees AS e
SET manager_id = m.employee_id
FROM hr.employees AS m
WHERE e.email = 'tara.bose@example.com'
  AND m.email = 'dev.khanna@example.com';

UPDATE hr.employees AS e
SET manager_id = m.employee_id
FROM hr.employees AS m
WHERE e.email = 'sara.thomas@example.com'
  AND m.email = 'ishaan.kapoor@example.com';

UPDATE hr.employees AS e
SET manager_id = m.employee_id
FROM hr.employees AS m
WHERE e.email = 'rahul.nair@example.com'
  AND m.email = 'ishaan.kapoor@example.com';

UPDATE hr.employees AS e
SET manager_id = m.employee_id
FROM hr.employees AS m
WHERE e.email = 'emma.wilson@example.com'
  AND m.email = 'rahul.nair@example.com';

UPDATE hr.employees AS e
SET manager_id = m.employee_id
FROM hr.employees AS m
WHERE e.email IN (
    'arjun.fernandes@example.com', 'leela.roy@example.com'
)
  AND m.email = 'pooja.menon@example.com';

UPDATE hr.employees AS e
SET manager_id = m.employee_id
FROM hr.employees AS m
WHERE e.email IN (
    'maya.joseph@example.com', 'nikhil.verma@example.com'
)
  AND m.email = 'karan.gupta@example.com';

INSERT INTO hr.salaries (
    employee_id, annual_salary, currency_code, effective_start, effective_end
)
SELECT e.employee_id, v.annual_salary::numeric, v.currency_code,
       v.effective_start::date, v.effective_end::date
FROM (VALUES
    ('vikram.rao@example.com', 2600000, 'INR', '2023-01-01', '2025-01-01'),
    ('vikram.rao@example.com', 2800000, 'INR', '2025-01-01', '2026-01-01'),
    ('vikram.rao@example.com', 3000000, 'INR', '2026-01-01', NULL),
    ('asha.patel@example.com', 2100000, 'INR', '2024-01-01', '2025-07-01'),
    ('asha.patel@example.com', 2400000, 'INR', '2025-07-01', NULL),
    ('neha.iyer@example.com', 1800000, 'INR', '2025-01-01', NULL),
    ('kabir.shah@example.com', 1650000, 'INR', '2024-01-01', '2026-06-16'),
    ('mira.sen@example.com', 2500000, 'INR', '2023-01-01', '2025-01-01'),
    ('mira.sen@example.com', 2800000, 'INR', '2025-01-01', NULL),
    ('aarav.mehta@example.com', 2100000, 'INR', '2025-04-01', NULL),
    ('riya.das@example.com', 1650000, 'INR', '2025-01-01', '2026-10-01'),
    ('dev.khanna@example.com', 2700000, 'INR', '2025-07-01', NULL),
    ('tara.bose@example.com', 2700000, 'INR', '2025-07-01', NULL),
    ('ishaan.kapoor@example.com', 2200000, 'INR', '2025-01-01', NULL),
    ('sara.thomas@example.com', 1750000, 'INR', '2024-01-01', '2026-04-01'),
    ('rahul.nair@example.com', 1900000, 'INR', '2025-01-01', NULL),
    ('emma.wilson@example.com', 1450000, 'INR', '2025-01-01', NULL),
    ('pooja.menon@example.com', 1750000, 'INR', '2025-01-01', NULL),
    ('arjun.fernandes@example.com', 1250000, 'INR', '2025-01-01', NULL),
    ('leela.roy@example.com', 1500000, 'INR', '2025-01-01', NULL),
    ('karan.gupta@example.com', 2300000, 'INR', '2025-01-01', NULL),
    ('maya.joseph@example.com', 1600000, 'INR', '2025-01-01', NULL),
    ('nikhil.verma@example.com', 2150000, 'INR', '2025-01-01', NULL)
) AS v(email, annual_salary, currency_code, effective_start, effective_end)
JOIN hr.employees AS e
  ON e.email = v.email
ON CONFLICT (employee_id, effective_start) DO NOTHING;

INSERT INTO hr.attendance (
    employee_id, attendance_date, attendance_status, hours_worked
)
SELECT e.employee_id, v.attendance_date::date, v.attendance_status, v.hours_worked::numeric
FROM (VALUES
    ('vikram.rao@example.com', '2026-10-01', 'PRESENT', 8.00),
    ('vikram.rao@example.com', '2026-10-02', 'REMOTE',  8.00),
    ('vikram.rao@example.com', '2026-10-05', 'PRESENT', 8.50),
    ('asha.patel@example.com', '2026-10-01', 'PRESENT', 8.00),
    ('asha.patel@example.com', '2026-10-02', 'LEAVE',   0.00),
    ('asha.patel@example.com', '2026-10-05', 'REMOTE',  7.50),
    ('neha.iyer@example.com',  '2026-10-01', 'REMOTE',  8.00),
    ('neha.iyer@example.com',  '2026-10-02', 'PRESENT', 8.00),
    ('neha.iyer@example.com',  '2026-10-05', 'ABSENT',  0.00),
    ('mira.sen@example.com',   '2026-10-01', 'PRESENT', 8.00),
    ('mira.sen@example.com',   '2026-10-02', 'PRESENT', 8.00),
    ('aarav.mehta@example.com','2026-10-01', 'REMOTE',  8.00),
    ('aarav.mehta@example.com','2026-10-02', 'PRESENT', 8.00),
    ('dev.khanna@example.com', '2026-10-01', 'PRESENT', 8.00),
    ('dev.khanna@example.com', '2026-10-02', 'ABSENT',  0.00),
    ('tara.bose@example.com',  '2026-10-01', 'REMOTE',  8.00),
    ('ishaan.kapoor@example.com','2026-10-01','PRESENT',8.00),
    ('rahul.nair@example.com', '2026-10-01', 'PRESENT', 8.00),
    ('rahul.nair@example.com', '2026-10-02', 'REMOTE',  8.00),
    ('emma.wilson@example.com','2026-10-01', 'LEAVE',   0.00),
    ('pooja.menon@example.com','2026-10-01', 'PRESENT', 8.00),
    ('arjun.fernandes@example.com','2026-10-01','REMOTE',8.00),
    ('leela.roy@example.com',  '2026-10-01', 'PRESENT', 8.00),
    ('karan.gupta@example.com','2026-10-01', 'PRESENT', 8.00),
    ('maya.joseph@example.com','2026-10-01', 'ABSENT',  0.00),
    ('nikhil.verma@example.com','2026-10-01','REMOTE',  8.00)
) AS v(email, attendance_date, attendance_status, hours_worked)
JOIN hr.employees AS e
  ON e.email = v.email
ON CONFLICT (employee_id, attendance_date) DO NOTHING;

-- Quick seed-data check (expected: 4 departments, 9 teams, 19 employees, 23 salary rows).
SELECT 'departments' AS entity, COUNT(*) AS row_count FROM hr.departments
UNION ALL
SELECT 'teams', COUNT(*) FROM hr.teams
UNION ALL
SELECT 'employees', COUNT(*) FROM hr.employees
UNION ALL
SELECT 'salaries', COUNT(*) FROM hr.salaries
UNION ALL
SELECT 'attendance', COUNT(*) FROM hr.attendance
ORDER BY entity;

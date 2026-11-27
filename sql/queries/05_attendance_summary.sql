-- Q5: Monthly attendance performance from the reusable reporting view.
-- Attendance rate = (Present + Remote) / (Present + Remote + Absent).
-- Approved leave is excluded from the denominator.

SELECT
    employee_name,
    attendance_month,
    present_days,
    remote_days,
    absent_days,
    leave_days,
    days_attended,
    attendance_rate_pct,
    total_hours_worked,
    CASE
        WHEN attendance_rate_pct IS NULL THEN 'NO ELIGIBLE DAYS'
        WHEN attendance_rate_pct >= 95 THEN 'ON TRACK'
        WHEN attendance_rate_pct >= 85 THEN 'REVIEW'
        ELSE 'LOW ATTENDANCE'
    END AS attendance_flag
FROM hr.v_monthly_attendance_summary
ORDER BY attendance_month DESC, attendance_rate_pct NULLS LAST, employee_name;

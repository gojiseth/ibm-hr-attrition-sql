--  Departments that exist
SELECT DISTINCT "Department" 
FROM employees 
ORDER BY "Department";

--  JobRoles that exist  
SELECT DISTINCT "JobRole" 
FROM employees 
ORDER BY "JobRole";

-- ===== STEP 1A: Check if data loaded correctly =====
-- Preview first 5 rows to confirm table + columns exist
SELECT * FROM employees LIMIT 5;

-- ===== STEP 1b: Total emplo counts =====
-- Q1: How many employees total?
SELECT COUNT(*) AS Total_Employees FROM employees;

-- ===== STEP 2: Attrition counts =====
-- Q2: How many left vs stayed?
SELECT "Attrition", COUNT(*) AS Count
FROM employees 
GROUP BY "Attrition";

-- ===== STEP 3: Attrition by Department =====
-- See which department has most people leaving
SELECT "Department", COUNT(*) AS Total, 
       SUM(CASE WHEN "Attrition" = 'Yes' THEN 1 ELSE 0 END) AS Left_Count
FROM employees 
GROUP BY "Department";

-- ===== STEP 4: Attrition Rate % by Department =====
-- Calculate % and sort: worst dept at top
SELECT "Department", COUNT(*) AS Total, 
       SUM(CASE WHEN "Attrition" = 'Yes' THEN 1 ELSE 0 END) AS Left_Count,
       ROUND(SUM(CASE WHEN "Attrition" = 'Yes' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS Attrition_Rate_Percent
FROM employees 
GROUP BY "Department"
ORDER BY Attrition_Rate_Percent DESC;

-- ===== STEP 5: Does DailyRate affect attrition? =====
-- Compare average salary for people who stayed vs left
SELECT "Attrition", 
       ROUND(AVG("DailyRate"), 2) AS Avg_DailyRate,
       COUNT(*) AS Count
FROM employees 
GROUP BY "Attrition";

-- ===== STEP 6: Attrition by Age Group & Salary =====
-- Check if younger + lower paid people leave more
SELECT 
    CASE 
        WHEN "Age" < 30 THEN 'Under 30'
        WHEN "Age" BETWEEN 30 AND 40 THEN '30-40'
        ELSE 'Over 40'
    END AS Age_Group,
    "Attrition",
    COUNT(*) AS Count,
    ROUND(AVG("DailyRate"), 2) AS Avg_DailyRate
FROM employees 
GROUP BY Age_Group, "Attrition"
ORDER BY Age_Group, "Attrition";

-- ===== STEP 7: Attrition by Department + Age Group =====
SELECT 
    "Department",
    CASE 
        WHEN "Age" < 30 THEN 'Under 30'
        WHEN "Age" BETWEEN 30 AND 40 THEN '30-40'
        ELSE 'Over 40'
    END AS Age_Group,
    COUNT(*) AS Total,
    SUM(CASE WHEN "Attrition" = 'Yes' THEN 1 ELSE 0 END) AS Left_Count,
    ROUND(SUM(CASE WHEN "Attrition" = 'Yes' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS Attrition_Rate_Percent
FROM employees 
GROUP BY "Department", Age_Group
ORDER BY Attrition_Rate_Percent DESC;

-- Step 8: Overtime Impact
SELECT "OverTime", COUNT(*) AS Total_Staff,
SUM(CASE WHEN "Attrition" = 'Yes' THEN 1 ELSE 0 END) AS Left_Count,
ROUND(SUM(CASE WHEN "Attrition" = 'Yes' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS attrition_rate_percent
FROM employees GROUP BY "OverTime" ORDER BY attrition_rate_percent DESC;


-- ===== STEP 8b: Does Overtime cause attrition? =====
-- Check if people working overtime quit more
SELECT "OverTime", "Attrition", COUNT(*) AS Count,
       ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER(PARTITION BY "OverTime"), 2) AS Percent_Within_Overtime
FROM employees 
GROUP BY "OverTime", "Attrition"
ORDER BY "OverTime", "Attrition";

-- STEP 9: Rank Job Roles by attrition inside each Department
SELECT "Department", "JobRole",
  ROUND(SUM(CASE WHEN "Attrition"='Yes' THEN 1 ELSE 0 END)*100.0/COUNT(*),2) AS attrition_rate,
  RANK() OVER (PARTITION BY "Department" ORDER BY SUM(CASE WHEN "Attrition"='Yes' THEN 1 ELSE 0 END)*100.0/COUNT(*) DESC) AS rank_in_dept
FROM employees GROUP BY "Department", "JobRole"

-- =====================================================================
-- STEP 10: WHERE + DISTINCT + HAVING - Single Table Toolkit
-- =====================================================================

-- 10A. WHERE - Filter rows BEFORE grouping
SELECT "Department", "OverTime", "Attrition", COUNT(*) AS Count
FROM employees 
WHERE "Department" = 'Sales' AND "OverTime" = 'Yes'
GROUP BY "Department", "OverTime", "Attrition";

-- 10B. DISTINCT - Unique values only
SELECT DISTINCT "JobRole"
FROM employees 
WHERE "Department" = 'Research & Development'
ORDER BY "JobRole";

-- 10C. HAVING - Filter groups AFTER grouping
SELECT "JobRole",
       COUNT(*) AS Total_Staff,
       SUM(CASE WHEN "Attrition" = 'Yes' THEN 1 ELSE 0 END) AS Left_Count,
       ROUND(SUM(CASE WHEN "Attrition" = 'Yes' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS Attrition_Rate_Percent
FROM employees 
GROUP BY "JobRole"
HAVING SUM(CASE WHEN "Attrition" = 'Yes' THEN 1 ELSE 0 END) > 25
ORDER BY Left_Count DESC;


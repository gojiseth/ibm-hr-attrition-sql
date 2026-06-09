\# HR Analytics Project - Employee Attrition Analysis

\# SQL Analysis using PostgreSQL 17 + pgAdmin 4



\## Dataset Overview

\- \*\*Source:\*\* IBM HR Analytics Employee Attrition Dataset

\- \*\*Size:\*\* 1470 employees, 35+ features

\- \*\*Tools:\*\* PostgreSQL 17, pgAdmin 4



\## ALL 14 STEPS WITH QUERIES + INSIGHTS + FINDINGS



\### STEP 1A: Verify Data Loaded

```sql

SELECT \* FROM employees LIMIT 5;Insight: Data validation before analysis

Finding: All 35 columns loaded correctly, data types match 
**Screenshot:** See Screenshots/Step1a_preview_data.png in the Screenshots folder

STEP 1B: Total Employee Count

SELECT COUNT(\*) AS Total Employees FROM employees; 

Insight: Baseline company size

Finding: 1470 employees total
**Screenshot:** See Screenshots/Step1b_total_count.png in the Screenshots folder

STEP 2: Overall Attrition Count

SELECT "Attrition", COUNT(\*) AS Count 

FROM employees 

GROUP BY "Attrition";

Insight: Company-wide attrition baseline

Finding: Yes = 237, No = 1233 → 16.12% attrition rate 
**Screenshot:** See Screenshots/Step2_Attrition_counts.png in the Screenshots folder


STEP3: Attrition by Department - Volume

SELECT "Department", COUNT(\*) AS Total, 

SUM(CASE WHEN "Attrition" = 'Yes' THEN 1 ELSE 0 END) AS Left Count 

FROM employees 

GROUP BY "Department" 

ORDER BY Left Count DESC;

Insight: Which department loses most people

Finding: R\&D 133 left, Sales 92 left, HR 12 left. R\&D has highest volume 
**Screenshot:** See Screenshots/Step3_Dept_count.png in the Screenshots folder


STEP 4: Attrition Rate % by Department 

SELECT "Department", COUNT(\*) AS Total,

SUM(CASE WHEN "Attrition" = 'Yes' THEN 1 ELSE 0 END) AS Left Count,

ROUND(SUM(CASE WHEN "Attrition" = 'Yes' THEN 1.0 ELSE 0 END) / COUNT(\*) \* 100, 2) AS Attrition\_Rate\_Percent 

FROM employees 

GROUP BY "Department" 

ORDER BY Attrition\_Rate\_Percent DESC;

Insight: Which department is riskiest

Finding: Sales 20.63%, HR 19.05%, R\&D 13.84%
**Screenshot:** See Screenshots/Step_4_dept_percentage.png in the Screenshots folder


STEP 5: Salary vs Attrition 

SELECT "Attrition", ROUND(AVG("Daily Rate"), 2) AS Avg\_Daily Rate, COUNT(\*) AS Count 

FROM employees 

GROUP BY "Attrition";

Insight: Pay gap impact on retention

Finding: Stayed avg $802.50 vs Left avg $750.36 → $52.14 gap&#x20;
**Screenshot:** See Screenshots/Step5_salary_attrition.png in the Screenshots folder

STEP 6:  Attrition by Age Group \& Salary

SELECT CASE 

&#x20; WHEN "Age" < 30 THEN 'Under 30' 

&#x20; WHEN "Age" BETWEEN 30 AND 39 THEN '30-39' 

&#x20; WHEN "Age" BETWEEN 40 AND 49 THEN '40-49' 

&#x20; ELSE 'Over 50' END AS Age Group,

COUNT(\*) AS Count,

SUM(CASE WHEN "Attrition" = 'Yes' THEN 1 ELSE 0 END) AS Left Count,

ROUND(SUM(CASE WHEN "Attrition" = 'Yes' THEN 1.0 ELSE 0 END) / COUNT(\*) \* 100, 2) AS Attrition\_Rate\_Percent 

FROM employees 

GROUP BY Age\_Group 

ORDER BY Attrition\_Rate\_Percent DESC;

Insight: Age is major retention factor

Finding: Under 30 = 27.91%, 30-39 = 13.84%, Over 40 = 11.18%
**Screenshot:** See Screenshots/Step6_age_salary_attrition.png in the Screenshots folder


STEP 7:  Attrition by Department + Age Group 

SELECT "Department",

CASE 

&#x20; WHEN "Age" < 30 THEN 'Under 30' 

&#x20; WHEN "Age" BETWEEN 30 AND 39 THEN '30-39' 

&#x20; WHEN "Age" BETWEEN 40 AND 49 THEN '40-49' 

&#x20; ELSE 'Over 50' END AS Age Group,

COUNT(\*) AS Total,

SUM(CASE WHEN "Attrition" = 'Yes' THEN 1 ELSE 0 END) AS Left Count,

ROUND(SUM(CASE WHEN "Attrition" = 'Yes' THEN 1.0 ELSE 0 END) / COUNT(\*) \* 100, 2) AS Attrition\_Rate\_Percent 

FROM employees 

GROUP BY "Department", Age Group 

ORDER BY "Department", Attrition\_Rate\_Percent DESC; 

Insight: High-risk department age combinations

Finding: Sales Under 30 = 35.71% attrition vs R\&D Over 40 = 9.52% 
**Screenshot:** See Screenshots/Step_7risk_group.png in the Screenshots folder


STEP 8A: Overtime Impact 

SELECT "Overtime", COUNT(\*) AS Total Staff,

SUM(CASE WHEN "Attrition" = 'Yes' THEN 1 ELSE 0 END) AS Left\_Count,

ROUND(SUM(CASE WHEN "Attrition" = 'Yes' THEN 1.0 ELSE 0 END) / COUNT(\*) \* 100, 2) AS attrition\_rate\_percent 

FROM employees 

GROUP BY "Overtime" 

ORDER BY attrition\_rate\_percent DESC; 

Insight: Overtime burns employees out

Finding: Overtime Yes = 30.53% vs No = 10.44%. 2.93x higher risk 
**Screenshot:** See Screenshots/Step8_Overtime_impact.png in the Screenshots folder


STEP 8B: Does Overtime cause attrition?

SELECT "Overtime", "Attrition", COUNT(\*) AS Count, 

ROUND(COUNT(\*) \* 100.0 / SUM(COUNT(\*)) OVER(PARTITION BY "Overtime"), 2) AS Percentage 

FROM employees 

GROUP BY "Overtime", "Attrition" 

ORDER BY "Overtime", "Attrition"; 

Insight: Detailed overtime vs attrition breakdown

Finding: Of employees with overtime, 30.53% left. Without overtime, 10.44% left 
**Screenshot:** See Screenshots/Step8b_Overtime_impact.png in the Screenshots folder


STEP 9: RANK() Within Department

SELECT "Department", "JobRole", COUNT(\*) AS Total,

SUM(CASE WHEN "Attrition" = 'Yes' THEN 1 ELSE 0 END) AS Left\_Count,

ROUND(SUM(CASE WHEN "Attrition" = 'Yes' THEN 1.0 ELSE 0 END) / COUNT(\*) \* 100, 2) AS attrition\_rate\_percent,

RANK() OVER(PARTITION BY "Department" ORDER BY SUM(CASE WHEN "Attrition" = 'Yes' THEN 1 ELSE 0 END) DESC) AS rank\_within\_dept 

FROM employees 

GROUP BY "Department", "JobRole" 

ORDER BY "Department", rank\_within\_dept;

Insight: #1 risk role per department

Finding: R\&D → Laboratory Technician Rank 1, 23.94%. HR → HR role Rank 1, 23.08%
**Screenshot:** See Screenshots/Step9_rank_window.png in the Screenshots folder


STEP 10A: WHERE Filter - Sales + Overtime

SELECT "Department", "Overtime", "Attrition", COUNT(\*) AS Count 

FROM employees 

WHERE "Department" = 'Sales' AND "Overtime" = 'Yes' 

GROUP BY "Department", "Overtime", "Attrition" 

ORDER BY "Department";

Insight: Deadliest combination filter

Finding: Sales + Overtime = 48 left out of 128 total = 37.5% attrition
**Screenshot:** See Screenshots/Step10a_Sales_Overtime.png in the Screenshots folder


STEP 10B: DISTINCT JobRoles in R\&D

SELECT DISTINCT "JobRole" 

FROM employees 

WHERE "Department" = 'Research \& Development' 

ORDER BY "JobRole";

Insight: Unique roles in R\&D department

Finding: 6 unique roles: Healthcare Rep, Lab Tech, Manager, R\&D Director, R\&D Scientist, etc.
**Screenshot:** See Screenshots/Step10b_Distinct_roles.png in the Screenshots folder


STEP 10C: HAVING Filter >25 Attritions

SELECT "JobRole", COUNT(\*) AS total\_staff,

SUM(CASE WHEN "Attrition" = 'Yes' THEN 1 ELSE 0 END) AS left\_count,

ROUND(SUM(CASE WHEN "Attrition" = 'Yes' THEN 1.0 ELSE 0 END) \* 100.0 / COUNT(\*), 2) AS attrition\_rate\_percent 

FROM employees 

GROUP BY "JobRole" 

HAVING SUM(CASE WHEN "Attrition" = 'Yes' THEN 1 ELSE 0 END) > 25 

ORDER BY left\_count DESC;

Insight: High-volume risk roles only

Finding: Sales Rep 35.48%, Lab Tech 23.94%, Research Scientist 16.10%. HAVING filters out HR with 12 left10 KEY BUSINESS 
**Screenshot:** See Screenshots/Step10c_Having.png in the Screenshots folder


INSIGHTS

1. Overall attrition 16.12% - 237 of 1470 employees left 
2. Sales department riskiest at 20.63% attrition rate 
3. R\&D has highest volume: 133 employees left
4. $52.14 pay gap: leavers earn less DailyRate
5. Under 30 age group: 27.91% attrition, 2.5x higher than seniors 
6. Overtime increases attrition 2.93x: 30.53% vs 10.44%
7. Sales Under 30 combo: 35.71% attrition, highest risk 
8. Sales + Overtime combo: 37.5% attrition, 2.3x company avg 
9. Sales Representative role: 35.48% attrition, highest risk role 
10. RANK() + HAVING identifies Lab Tech 23.94% as top R\&D risk 



Technical Skills

PostgreSQL 17, GROUP BY, CASE WHEN, RANK() OVER(PARTITION BY), WHERE, HAVING, DISTINCT, Window Functions 


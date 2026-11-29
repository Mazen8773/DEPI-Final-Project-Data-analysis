-- HR Analytics Dashboard: Week 4 SQL objects
-- Grain: DimEmployee = one row per employee; FactPerformanceRating = one row per review.
-- Import the two supplied CSVs into dbo.DimEmployee and dbo.FactPerformanceRating first.
CREATE OR ALTER VIEW dbo.vw_HR_KPI_Summary AS
SELECT COUNT(*) AS TotalEmployees,
       SUM(CASE WHEN LOWER(LTRIM(RTRIM(Attrition)))='yes' THEN 1 ELSE 0 END) AS EmployeesLeft,
       CAST(100.0*SUM(CASE WHEN LOWER(LTRIM(RTRIM(Attrition)))='yes' THEN 1 ELSE 0 END)/NULLIF(COUNT(*),0) AS decimal(6,2)) AS AttritionRatePct,
       CAST(AVG(1.0*Age) AS decimal(6,2)) AS AverageAge,
       CAST(AVG(1.0*Salary) AS decimal(18,2)) AS AverageSalary
FROM dbo.DimEmployee;
GO
CREATE OR ALTER VIEW dbo.vw_HR_EmployeesByDepartment AS
SELECT Department, COUNT(*) AS EmployeeCount,
       SUM(CASE WHEN LOWER(LTRIM(RTRIM(Attrition)))='yes' THEN 1 ELSE 0 END) AS EmployeesLeft,
       CAST(100.0*SUM(CASE WHEN LOWER(LTRIM(RTRIM(Attrition)))='yes' THEN 1 ELSE 0 END)/NULLIF(COUNT(*),0) AS decimal(6,2)) AS AttritionRatePct
FROM dbo.DimEmployee GROUP BY Department;
GO
CREATE OR ALTER VIEW dbo.vw_HR_SatisfactionByDepartment AS
SELECT Department, AVG(avg_jobsatisfaction) AS AvgJobSatisfaction
FROM dbo.EmployeeAnalysis
GROUP BY Department;
GO
CREATE OR ALTER VIEW dbo.vw_HR_AttritionByOvertime AS
SELECT OverTime, COUNT(*) AS EmployeeCount,
       SUM(CASE WHEN LOWER(LTRIM(RTRIM(Attrition)))='yes' THEN 1 ELSE 0 END) AS EmployeesLeft,
       CAST(100.0*SUM(CASE WHEN LOWER(LTRIM(RTRIM(Attrition)))='yes' THEN 1 ELSE 0 END)/NULLIF(COUNT(*),0) AS decimal(6,2)) AS AttritionRatePct
FROM dbo.DimEmployee GROUP BY OverTime;
GO

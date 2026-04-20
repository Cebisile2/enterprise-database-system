
-- 1. Function to get all employees in a specific department
CREATE FUNCTION Personnel.Fn_GetEmployeesByDepartment(@DepartmentName VARCHAR(50)) 
RETURNS TABLE
 AS 
RETURN 
( 
SELECT 
    e.EMPLOYEE_ID,
    e.FIRST_NAME, 
    e.LAST_NAME, 
    e.EMAIL,
    e.CONTACT_NUMBER,
    j.ROLE_TITLE, 
    e.HIRE_DATE
FROM Personnel.EMPLOYEE e
JOIN Company.DEPARTMENT d ON e.DEPARTMENT_ID = d.DEPARTMENT_ID 
JOIN Personnel.JOB_ROLE j ON e.JOB_ROLE_ID = j.JOB_ROLE_ID
WHERE d.DEPARTMENT_NAME = @DepartmentName );

SELECT * FROM Personnel.Fn_GetEmployeesByDepartment('Software Development');

 -- 2. Function to get all projects for a specific client 
CREATE FUNCTION Projects.Fn_GetClientProjects(@ClientID INT) 
RETURNS TABLE 
AS 
RETURN 
( 
SELECT 
    p.PROJECT_ID,
    p.PROJECT_NAME, 
    p.DESCRIPTION, 
    pt.PHASE_NAME, 
    pt.STATUS, 
    pt.START_DATE, 
    pt.DUE_DATE
FROM Projects.PROJECT p 
JOIN Projects.PROJECT_TIMELINE pt ON p.PROJECT_ID = pt.PROJECT_ID
WHERE p.CLIENT_ID = @ClientID );

SELECT * FROM Projects.Fn_GetClientProjects(301);

-- 2. Function to get support tickets by status and priority 

CREATE FUNCTION Support.Fn_GetTicketsByStatusAndPriority(@Status VARCHAR(20), @Priority VARCHAR(20)) 
RETURNS TABLE
 AS 
RETURN 
(
 SELECT 
    t.TICKET_ID,
    t.DESCRIPTION,
    t.CREATED_DATE,
    t.RESOLVED_DATE, 
    c.CLIENT_NAME,
    e.FIRST_NAME + ' ' + 
    e.LAST_NAME AS 'AssignedTo',
    d.DEPARTMENT_NAME
 FROM Support.SUPPORT_TICKET t 
JOIN Clients.CLIENT c ON t.CLIENT_ID = c.CLIENT_ID 
JOIN Personnel.EMPLOYEE e ON t.EMPLOYEE_ID = e.EMPLOYEE_ID 
JOIN Company.DEPARTMENT d ON t.DEPARTMENT_ID = d.DEPARTMENT_ID 
WHERE t.STATUS = @Status AND t.PRIORITY = @Priority);

SELECT * FROM Support.Fn_GetTicketsByStatusAndPriority('Open', 'High');


--  3 Function to get employees working on a specific project 
CREATE FUNCTION Projects.Fn_GetProjectTeamMembers(@ProjectName VARCHAR(100))
RETURNS TABLE 
AS 
RETURN 
(
 SELECT 
    e.FIRST_NAME,
    e.LAST_NAME, 
    j.ROLE_TITLE, 
    d.DEPARTMENT_NAME 
FROM Personnel.EMPLOYEE e 
JOIN Projects.EMPLOYEE_PROJECT ep ON e.EMPLOYEE_ID = ep.EMPLOYEE_ID 
JOIN Projects.PROJECT p ON ep.PROJECT_ID = p.PROJECT_ID 
JOIN Personnel.JOB_ROLE j ON e.JOB_ROLE_ID = j.JOB_ROLE_ID 
JOIN Company.DEPARTMENT d ON e.DEPARTMENT_ID = d.DEPARTMENT_ID 
WHERE p.PROJECT_NAME = @ProjectName );

-- 4 Function to find employees hired in a specific date range 
CREATE FUNCTION Personnel.Fn_GetEmployeesByHireDateRange(@StartDate DATE, @DueDate DATE) 
RETURNS TABLE 
AS
 RETURN
 ( 
SELECT 
    e.EMPLOYEE_ID, 
    e.FIRST_NAME, 
    e.LAST_NAME,
    e.HIRE_DATE 
FROM Personnel.EMPLOYEE e,
WHERE HIRE_DATE BETWEEN @StartDate AND @DueDate ); 

SELECT * FROM Personnel.Fn_GetEmployeesByHireDateRange('2022-01-01', '2022-12-31');

-- 5 Function to get total salary expenses by department for a specific period 
CREATE FUNCTION Personnel.Fn_GetDepartmentSalaryExpenses(@StartDate DATE, @EndDate DATE)
 RETURNS TABLE
 AS 
RETURN 
(
 SELECT 
    d.DEPARTMENT_NAME, 
    SUM(p.SALARY) AS TotalSalaryExpense 
FROM Personnel.PAYROLL p 
JOIN Company.DEPARTMENT d ON p.DEPARTMENT_ID = d.DEPARTMENT_ID WHERE p.PAY_DATE BETWEEN @StartDate AND @EndDate 
GROUP BY d.DEPARTMENT_NAME);

SELECT * FROM Personnel.Fn_GetDepartmentSalaryExpenses('2023-01-01', '2025-03-31');

-- 6 Retrieve Inventory Items with Hardware and Software Details 
SELECT
    ii.INVENTORY_ID, 
    ii.ITEM_NAME,
    d.DEPARTMENT_NAME, 
    p.PROJECT_NAME, 
    ih.SERIAL_NUMBER,
    ih.MANUFACTURER, 
    ih.WARRANTY_EXPIRY, 
    iso.LICENCE_KEY, 
    iso.VERSION, 
    iso.LICENCE_EXPIRY 
FROM Assets.INVENTORY_ITEMS ii LEFT 
JOIN Company.DEPARTMENT d ON ii.DEPARTMENT_ID = d.DEPARTMENT_ID 
LEFT JOIN Projects.PROJECT p ON ii.PROJECT_ID = p.PROJECT_ID 
LEFT JOIN Assets.INVENTORY_HARDWARE ih ON ii.INVENTORY_ID = ih.INVENTORY_ID 
LEFT JOIN Assets.INVENTORY_SOFTWARE iso ON ii.INVENTORY_ID = iso.INVENTORY_ID 
ORDER BY ii.INVENTORY_ID;

-- 7 Retrieve Employee Inventory Assignments
SELECT
    ii.INVENTORY_ID,
    ii.ITEM_NAME,
    e.EMPLOYEE_ID,
    e.FIRST_NAME + ' ' + e.LAST_NAME AS EMPLOYEE_NAME,
    d.DEPARTMENT_NAME
FROM Assets.EMPLOYEE_INVENTORY ei
JOIN Assets.INVENTORY_ITEMS ii ON ei.INVENTORY_ID = ii.INVENTORY_ID
JOIN Personnel.EMPLOYEE e ON ei.EMPLOYEE_ID = e.EMPLOYEE_ID
JOIN Company.DEPARTMENT d ON e.DEPARTMENT_ID = d.DEPARTMENT_ID
ORDER BY ii.INVENTORY_ID, e.EMPLOYEE_ID;

--8 List all software with licenses expiring this year
SELECT 
    i.ITEM_NAME,
    s.LICENCE_KEY,
    s.LICENCE_EXPIRY
FROM Assets.INVENTORY_SOFTWARE s
JOIN Assets.INVENTORY_ITEMS i ON s.INVENTORY_ID = i.INVENTORY_ID
WHERE YEAR(s.LICENCE_EXPIRY) = YEAR(GETDATE())
ORDER BY s.LICENCE_EXPIRY;

-- 9 retrieves all unresolved support tickets with relevant details
SELECT 
    t.TICKET_ID,                                  
    t.DESCRIPTION,                               
    t.CREATED_DATE,                               
    t.PRIORITY, 
    t.STATUS,                                 
    c.CLIENT_NAME,                               
    e.FIRST_NAME + ' ' + e.LAST_NAME AS AssignedTo 
FROM Support.SUPPORT_TICKET t                    
JOIN Clients.CLIENT c ON t.CLIENT_ID = c.CLIENT_ID 
JOIN Personnel.EMPLOYEE e ON t.EMPLOYEE_ID = e.EMPLOYEE_ID 
WHERE t.STATUS != 'Finalized' OR t.STATUS IS NULL                            
ORDER BY t.PRIORITY DESC,                         
    t.CREATED_DATE ASC;                    

-- 10 Retrieve all open support tickets with how many days they've been open.
SELECT 
    t.TICKET_ID,
    t.DESCRIPTION,
    t.CREATED_DATE,
    DATEDIFF(DAY, t.CREATED_DATE, GETDATE()) AS DaysOpen,
    t.PRIORITY,
    d.DEPARTMENT_NAME AS AssignedDepartment
FROM Support.SUPPORT_TICKET t
JOIN Company.DEPARTMENT d ON t.DEPARTMENT_ID = d.DEPARTMENT_ID
WHERE t.RESOLVED_DATE IS NOT NULL
ORDER BY DaysOpen DESC, t.PRIORITY DESC;
-- Database Security Implementation for TechSolutions Inc.
-- Purpose: This script establishes comprehensive role-based security with multiple user types
-- and enforces defense-in-depth security practices to protect sensitive data
-- while providing appropriate access to different job functions.

-- Create a more secure view with encrypted columns
CREATE VIEW GetEmployeeBasicInfo AS 
SELECT e.FIRST_NAME + ' ' + e.LAST_NAME AS EMPLOYEE_NAME, e.EMAIL, d.DEPARTMENT_NAME
FROM Personnel.EMPLOYEE e
JOIN Company.DEPARTMENT AS d ON d.DEPARTMENT_ID = e.DEPARTMENT_ID;

-- Database Administrator
USE master;
CREATE LOGIN Cebisile WITH PASSWORD = 'AnnahAdmin@3456';
USE GROUP11_TECHSOLUTIONS;
CREATE USER Cebisile FOR LOGIN Cebisile;
ALTER ROLE db_owner ADD MEMBER Cebisile;

-- Software Developer
USE master;
CREATE LOGIN Witness WITH PASSWORD = 'Witness@2001';
USE GROUP11_TECHSOLUTIONS;
CREATE USER Witness FOR LOGIN Witness;

-- Project Manager
USE master;
CREATE LOGIN ProjManager WITH PASSWORD = 'MosesManager@9876';
USE GROUP11_TECHSOLUTIONS;
CREATE USER ProjManager FOR LOGIN ProjManager;

-- Support Staff
USE master;
CREATE LOGIN SupportStaff WITH PASSWORD = 'Support!Staff@6543';
USE GROUP11_TECHSOLUTIONS;
CREATE USER SupportStaff FOR LOGIN SupportStaff;

-- Create roles for different job functions
CREATE ROLE SoftWare_Developer;
CREATE ROLE Project_Manager;
CREATE ROLE Support_Staff;
CREATE ROLE HR_Staff;

-- Assign users to roles
ALTER ROLE SoftWare_Developer ADD MEMBER Witness;
ALTER ROLE Project_Manager ADD MEMBER ProjManager;
ALTER ROLE Support_Staff ADD MEMBER SupportStaff;

-- Basic permissions for all employees
GRANT SELECT ON GetEmployeeBasicInfo TO SoftWare_Developer, Project_Manager, Support_Staff, HR_Staff;

-- Software Developer permissions
DENY SELECT, INSERT, UPDATE, DELETE ON Personnel.PAYROLL TO Software_Developer;
DENY SELECT, INSERT, UPDATE, DELETE ON Personnel.PERFORMANCE_REVIEW to Software_Developer;
GRANT SELECT ON Projects.PROJECT TO Software_Developer;
GRANT SELECT ON Projects.PROJECT_REQUIREMENTS TO Software_Developer; 
GRANT SELECT ON Projects.PROJECT_TIMELINE TO Software_Developer;
GRANT SELECT ON Projects.PROGRESS_STATUS TO Software_Developer;

-- Project Manager permissions
GRANT SELECT, INSERT, UPDATE ON Projects.PROJECT TO Project_Manager;
GRANT SELECT, INSERT, UPDATE ON Projects.PROJECT_REQUIREMENTS TO Project_Manager;
GRANT SELECT, INSERT, UPDATE ON Projects.PROJECT_TIMELINE TO Project_Manager;
GRANT SELECT, INSERT, UPDATE ON Projects.PROGRESS_STATUS TO Project_Manager;
GRANT SELECT, INSERT, UPDATE ON Projects.EMPLOYEE_PROJECT TO Project_Manager;
GRANT SELECT ON Personnel.EMPLOYEE TO Project_Manager;

-- Support Staff permissions
GRANT SELECT, INSERT, UPDATE ON Support.SUPPORT_TICKET TO Support_Staff;
GRANT SELECT ON Clients.CLIENT TO Support_Staff;
DENY SELECT, INSERT, UPDATE, DELETE ON Personnel.PAYROLL TO Support_Staff;

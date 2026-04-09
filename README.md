# Credit-Risk-and-Loan-Lifecycle-Management-Using-SQL

 Credit Risk and Loan Lifecycle Management is a SQL-based financial data project designed to simulate a retail banking environment. The project focuses on tracking customer loan lifecycles, analyzing repayment behaviors, and identifying high-risk borrowers using advanced relational database techniques.

By leveraging a dataset of 12,000+ records (Customers, Loans, and Repayments), this project demonstrates the ability to extract actionable business intelligence from raw financial data.

Tech Stack
Database: MySQL

Data Generation: Python (Faker & Pandas)

Tools: MySQL Workbench

Database Schema
The project utilizes a relational schema with three core tables:

Customers: Demographic and financial health data (Credit Scores, Annual Income).

Loan_Accounts: Specifics of the debt (Principal, Interest Rates, Terms).

Repayments: Transactional history of loan servicing and delinquency tracking.

-- Key Business Insights Extracted
The project solves critical banking problems through complex SQL queries:

1. Risk Segmentation
Using Common Table Expressions (CTEs), customers are categorized into income tiers to analyze loan distribution and identify "Concentration Risk."

2. Delinquency & Performance
Identified "Ghost Customers" (registered but no loans) and "Late Payers" using Left/Right Exclusive Joins to help marketing and collections departments.

3. Behavioral Analysis
Utilized Self-Joins on the Repayments table to calculate the frequency of payments and detect gaps in borrower behavior.

4. Financial Health Audit
Created a logic-based report to find loans where the average payment is less than 1% of the total principal, flagging potential long-term defaults.

-- Core SQL Features Demonstrated
Joins: Inner, Left, Right, Exclusive, and Self-Joins.

Aggregations: SUM(), AVG(), COUNT() with GROUP BY optimization.

Window Functions & Date Math: DATEDIFF and DATE_SUB for time-series analysis.

CTE (Common Table Expressions): Modularizing complex logic for better readability.

Data Integrity: Implementation of Primary Keys, Foreign Keys, and ENUM constraints.

-- How to Use
Setup: Run the DDL script provided in the repository to create the CreditGuard_DB database.

Data Ingestion: Import the generated .csv files using the MySQL Table Data Import Wizard.

Analysis: Execute the queries in the analysis.sql file to view the risk reports and performance metrics.

-- Future Enhancements
Implementing a Stored Procedure to automatically calculate late fees.

Creating a Database View for a real-time Risk Dashboard.

Integration with Power BI/Tableau for visual trend analysis.

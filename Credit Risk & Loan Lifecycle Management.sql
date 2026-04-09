CREATE DATABASE CreditGuard_DB;
USE CreditGuard_DB;

-- 1. Customers Table
CREATE TABLE Customers (
    CustomerID INT PRIMARY KEY,
    FirstName VARCHAR(50),
    LastName VARCHAR(50),
    AnnualIncome DECIMAL(12, 2),
    CreditScore INT,
    EmploymentStatus ENUM('Employed', 'Self-Employed', 'Unemployed', 'Student')
);

-- 2. Loan Accounts Table
CREATE TABLE Loan_Accounts (
    LoanID INT PRIMARY KEY,
    CustomerID INT,
    LoanAmount DECIMAL(12, 2),
    InterestRate DECIMAL(5, 2),
    TermMonths INT,
    StartDate DATE,
    FOREIGN KEY (CustomerID) REFERENCES Customers(CustomerID)
);

-- 3. Repayments Table
CREATE TABLE Repayments (
    PaymentID INT PRIMARY KEY,
    LoanID INT,
    AmountPaid DECIMAL(12, 2),
    PaymentDate DATE,
    LateFeeApplied BOOLEAN,
    FOREIGN KEY (LoanID) REFERENCES Loan_Accounts(LoanID)
);

SELECT * FROM customers;

SELECT * FROM loan_accounts;

SELECT * FROM repayments;
DESC repayments;

-- Joins 
-- LEFT JOIN

SELECT 
	c.CustomerID, c.AnnualIncome, c.CreditScore,c.EmploymentStatus,
	l.loanID,l.LoanAmount,l.InterestRate,l.TermMonths,l.StartDate
FROM customers c 
LEFT JOIN
loan_accounts l
ON c.CustomerID = l.CustomerID;

-- RIGHT JOIN
SELECT 
	c.CustomerID, c.AnnualIncome, c.CreditScore,c.EmploymentStatus,
	l.loanID,l.LoanAmount,l.InterestRate,l.TermMonths,l.StartDate
FROM customers c 
RIGHT JOIN
loan_accounts l
ON c.CustomerID = l.CustomerID;

-- INNER JOIN

SELECT 
	c.CustomerID, c.AnnualIncome, c.CreditScore,c.EmploymentStatus,
	l.loanID,l.LoanAmount,l.InterestRate,l.TermMonths,l.StartDate
FROM customers c 
INNER JOIN
loan_accounts l
ON c.CustomerID = l.CustomerID;

-- Left Exclusive Join
SELECT 
	c.CustomerID, c.AnnualIncome, c.CreditScore,c.EmploymentStatus,
	l.loanID,l.LoanAmount,l.InterestRate,l.TermMonths,l.StartDate
FROM customers c 
LEFT JOIN
loan_accounts l
ON c.CustomerID = l.CustomerID
WHERE l.CustomerId IS NULL;

-- Right Exclusive Join
SELECT 
	c.CustomerID, c.AnnualIncome, c.CreditScore,c.EmploymentStatus,
	l.loanID,l.LoanAmount,l.InterestRate,l.TermMonths,l.StartDate
FROM customers c 
RIGHT JOIN
loan_accounts l
ON c.CustomerID = l.CustomerID
WHERE c.CustomerId IS NULL;

-- 3 Tables
SELECT 
	CONCAT_WS(' ',c.FirstName,c.LastName) 'CustomerName',c.CreditScore,
	l.LoanAmount,l.TermMonths,l.StartDate,l.InterestRate,
    r.AmountPaid,r.PaymentDate,r.LateFeeApplied,
    (l.LoanAmount - r.AmountPaid) RemainingAmount
FROM customers c 
RIGHT JOIN loan_accounts l ON c.CustomerID = l.CustomerID
RIGHT JOIN repayments r ON l.LoanID = r.LoanID;


-- Self Join
SELECT 
    p1.LoanID,
    p1.PaymentDate AS FirstPayment,
    p1.AmountPaid AS FirstAmount,
    p2.PaymentDate AS NextPayment,
    p2.AmountPaid AS NextAmount,
    DATEDIFF(p2.PaymentDate, p1.PaymentDate) AS DaysBetweenPayments
FROM Repayments p1
JOIN Repayments p2 ON p1.LoanID = p2.LoanID
WHERE p2.PaymentDate > p1.PaymentDate
ORDER BY p1.LoanID, p1.PaymentDate;



-- 1. The Basic Audit
-- List all customers who have an active loan, along with the amount they borrowed.
SELECT CONCAT_WS(" ",c.FirstName, c.LastName) Name, l.LoanAmount,l.LoanID
FROM Customers c
INNER JOIN Loan_Accounts l ON c.CustomerID = l.CustomerID;

-- 2. Finding "Ghost" Customers
-- Identify customers who have registered in the system but have not taken out any loans yet.
SELECT  COUNT(CONCAT_WS(" ",c.FirstName, c.LastName)) Total
FROM Customers c
LEFT JOIN Loan_Accounts l ON c.CustomerID = l.CustomerID
WHERE l.LoanID IS NULL;

-- 3. High-Interest Risk Report
-- Retrieve the names of customers who have a credit score below 600 and are paying an interest rate higher than 12%.
SELECT CONCAT_WS(" ",c.FirstName, c.LastName) Name,
	l.InterestRate,
    c.CreditScore
FROM Customers c
JOIN Loan_Accounts l ON c.CustomerID = l.CustomerID
WHERE c.CreditScore < 600 AND l.InterestRate > 12.0;

-- 4. Detailed Repayment History
-- Display the PaymentID, AmountPaid, and the LoanAmount it was applied to for all payments made in the last 6 months.
SELECT r.PaymentID, r.AmountPaid, l.LoanAmount, r.PaymentDate
FROM Repayments r
JOIN Loan_Accounts l ON r.LoanID = l.LoanID
WHERE r.PaymentDate >= DATE_SUB(CURDATE(), INTERVAL 6 MONTH);

-- 5. The "Late Payer" Directory
-- Show the Full Name, Loan ID, and Payment Date for every instance where a late fee was applied.
SELECT CONCAT(c.FirstName, ' ', c.LastName) AS FullName, l.LoanID, r.PaymentDate
FROM Customers c
JOIN Loan_Accounts l ON c.CustomerID = l.CustomerID
JOIN Repayments r ON l.LoanID = r.LoanID
WHERE r.LateFeeApplied = 1;

-- 6. Total Collection per Customer
-- Find the total amount paid toward loans by each customer. Include their name and total paid.
SELECT c.CustomerID, c.FirstName, SUM(r.AmountPaid) AS TotalPaid
FROM Customers c
JOIN Loan_Accounts l ON c.CustomerID = l.CustomerID
JOIN Repayments r ON l.LoanID = r.LoanID
GROUP BY c.CustomerID, c.FirstName;

-- 7. Risk Tier Analysis
-- Count how many loans each group has taken.
WITH IncomeTiers AS (
    SELECT CustomerID,
           CASE WHEN AnnualIncome > 1500000 THEN 'High'
                WHEN AnnualIncome < 500000 THEN 'Low'
                ELSE 'Medium' END AS Tier
    FROM Customers
)
SELECT t.Tier, COUNT(l.LoanID) AS LoanCount
FROM IncomeTiers t
JOIN Loan_Accounts l ON t.CustomerID = l.CustomerID
GROUP BY t.Tier;

-- 8. Average Payment vs. Loan Amount
-- Loans where the average payment is less than 1% of the total LoanAmount.
WITH AvgPayments AS (
    SELECT LoanID, AVG(AmountPaid) AS AvgPaid
    FROM Repayments
    GROUP BY LoanID
)
SELECT l.LoanID, l.LoanAmount, ap.AvgPaid
FROM Loan_Accounts l
JOIN AvgPayments ap ON l.LoanID = ap.LoanID
WHERE ap.AvgPaid < (l.LoanAmount * 0.01);

-- 9. Borrower Concentration
-- Find the top 5 customers who have the highest total debt (sum of all their loans), then list their specific employment status.
WITH DebtRank AS (
    SELECT CustomerID, SUM(LoanAmount) AS TotalDebt
    FROM Loan_Accounts
    GROUP BY CustomerID
)
SELECT CONCAT_WS(" ",c.FirstName, c.LastName) Name, c.EmploymentStatus, dr.TotalDebt
FROM Customers c
JOIN DebtRank dr ON c.CustomerID = dr.CustomerID
ORDER BY dr.TotalDebt DESC
LIMIT 5;
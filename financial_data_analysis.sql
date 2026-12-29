CREATE DATABASE financial_project;
USE financial_project;
SELECT * FROM master_data LIMIT 5;


-- Query 1: Total expense by department , which department spends the most

SELECT m.Department_Name,
       COUNT(*) AS Total_Entries,
       ROUND(SUM(e.Amount), 2) AS Total_Expense
FROM expense e
JOIN (SELECT DISTINCT Department_ID, Department_Name FROM master_data) m
  ON e.Department_ID = m.Department_ID
GROUP BY m.Department_Name
ORDER BY Total_Expense DESC;


-- Query 2:  Total expense by category , which expense category costs the most

SELECT m.Category_Name,
       COUNT(*) AS Total_Entries,
       ROUND(SUM(e.Amount), 2) AS Total_Expense
FROM expense e
JOIN (SELECT DISTINCT Category_ID, Category_Name FROM master_data) m
  ON e.Category_ID = m.Category_ID
GROUP BY m.Category_Name
ORDER BY Total_Expense DESC;

-- Query 3: Monthly revenue trend the best and weakest revenue months

SELECT Month, Month_Num,
       COUNT(*) AS Total_Entries,
       ROUND(SUM(Revenue_Amount), 2) AS Total_Revenue
FROM revenue
GROUP BY Month, Month_Num
ORDER BY Month_Num;


-- Query 4: Invoice payment status and outstanding amount ,how much money is still pending from customers

SELECT Payment_Status,
       COUNT(*) AS Total_Invoices,
       ROUND(SUM(Invoice_Amount), 2) AS Total_Invoice_Amount,
       ROUND(SUM(Outstanding_Amount), 2) AS Total_Outstanding
FROM invoice
GROUP BY Payment_Status
ORDER BY Total_Outstanding DESC;


-- Query 5 : Budget vs actual expense , whether total spending stayed within the planned budget

SELECT
  (SELECT ROUND(SUM(Budget_Amount), 2) FROM budget) AS Total_Budget,
  (SELECT ROUND(SUM(Amount), 2) FROM expense) AS Total_Expense,
  (SELECT ROUND(SUM(Amount), 2) FROM expense)
    - (SELECT ROUND(SUM(Budget_Amount), 2) FROM budget) AS Difference;
    
    
 -- Query 6: Total revenue by region , the highest revenue generating region

SELECT m.Region_Name,
       COUNT(*) AS Total_Entries,
       ROUND(SUM(r.Revenue_Amount), 2) AS Total_Revenue
FROM revenue r
JOIN (SELECT DISTINCT Region_ID, Region_Name FROM master_data) m
ON r.Region_ID = m.Region_ID
GROUP BY m.Region_Name
ORDER BY Total_Revenue DESC;


desc invoice;
desc expense;
desc master_data;
desc revenue;

 -- Query 7: Top 10 customers with highest outstanding amount,customers who owe the most money

SELECT COALESCE(m.Customer_Name, i.Customer_ID) AS Customer_Name,
       COUNT(*) AS Total_Invoices,
       ROUND(SUM(i.Invoice_Amount), 2) AS Total_Billed,
       ROUND(SUM(i.Outstanding_Amount), 2) AS Total_Outstanding
FROM invoice i
LEFT JOIN (SELECT Customer_ID, MAX(Customer_Name) AS Customer_Name
           FROM master_data
           GROUP BY Customer_ID) m
  ON i.Customer_ID = m.Customer_ID
GROUP BY i.Customer_ID, m.Customer_Name
ORDER BY Total_Outstanding DESC
LIMIT 10;


-- Query 8: Department wise profit , which department earns more than it spends

SELECT r.Department_Name,
       ROUND(r.Total_Revenue, 2) AS Total_Revenue,
       ROUND(e.Total_Expense, 2) AS Total_Expense,
       ROUND(r.Total_Revenue - e.Total_Expense, 2) AS Profit
FROM (SELECT Department_ID, MAX(Department_Name) AS Department_Name,
             SUM(Revenue_Amount) AS Total_Revenue
      FROM revenue
      GROUP BY Department_ID) r
JOIN (SELECT Department_ID, SUM(Amount) AS Total_Expense
      FROM expense
      GROUP BY Department_ID) e
  ON r.Department_ID = e.Department_ID
ORDER BY Profit DESC;


-- Query 9: Month wise profit , the most and least profitable months

SELECT r.Month_No,
       r.Month_Name,
       ROUND(r.Total_Revenue, 2) AS Total_Revenue,
       ROUND(e.Total_Expense, 2) AS Total_Expense,
       ROUND(r.Total_Revenue - e.Total_Expense, 2) AS Profit
FROM (SELECT MONTH(Date) AS Month_No,
             MONTHNAME(Date) AS Month_Name,
             SUM(Revenue_Amount) AS Total_Revenue
      FROM revenue
      GROUP BY MONTH(Date), MONTHNAME(Date)) r
JOIN (SELECT MONTH(Date) AS Month_No,
             SUM(Amount) AS Total_Expense
      FROM expense
      GROUP BY MONTH(Date)) e
  ON r.Month_No = e.Month_No
ORDER BY r.Month_No;


-- Query 10: Outstanding amount by overdue days , how long customer payments have been pending

SELECT
  CASE
    WHEN DATEDIFF((SELECT MAX(Due_Date) FROM invoice), Due_Date) <= 30
      THEN '0-30 days'
    WHEN DATEDIFF((SELECT MAX(Due_Date) FROM invoice), Due_Date) <= 60
      THEN '31-60 days'
    WHEN DATEDIFF((SELECT MAX(Due_Date) FROM invoice), Due_Date) <= 90
      THEN '61-90 days'
    ELSE 'More than 90 days'
  END AS Overdue_Period,
  COUNT(*) AS Total_Invoices,
  ROUND(SUM(Outstanding_Amount), 2) AS Total_Outstanding
FROM invoice
WHERE Outstanding_Amount > 0
GROUP BY Overdue_Period
ORDER BY MIN(DATEDIFF((SELECT MAX(Due_Date) FROM invoice), Due_Date));


-- Query 11: Region wise collection performance , which region pays on time

SELECT m.Region_Name,
       COUNT(*) AS Total_Invoices,
       ROUND(SUM(i.Invoice_Amount), 2) AS Total_Billed,
       ROUND(SUM(i.Invoice_Amount - i.Outstanding_Amount), 2) AS Collected_Amount,
       ROUND(SUM(i.Outstanding_Amount), 2) AS Outstanding_Amount,
       ROUND(SUM(i.Invoice_Amount - i.Outstanding_Amount) * 100
             / SUM(i.Invoice_Amount), 2) AS Collection_Percent
FROM invoice i
JOIN (SELECT DISTINCT Customer_ID, Region_Name
      FROM master_data
      WHERE Customer_ID IS NOT NULL) m
  ON i.Customer_ID = m.Customer_ID
GROUP BY m.Region_Name
ORDER BY Collection_Percent DESC;


-- Query 12: Overall financial summary ,complete financial health in one row

SELECT
  ROUND((SELECT SUM(Revenue_Amount) FROM revenue), 2) AS Total_Revenue,
  ROUND((SELECT SUM(Amount) FROM expense), 2) AS Total_Expense,
  ROUND((SELECT SUM(Revenue_Amount) FROM revenue)
      - (SELECT SUM(Amount) FROM expense), 2) AS Total_Profit,
  ROUND(((SELECT SUM(Revenue_Amount) FROM revenue)
      - (SELECT SUM(Amount) FROM expense)) * 100
      / (SELECT SUM(Revenue_Amount) FROM revenue), 2) AS Profit_Margin_Percent,
  ROUND((SELECT SUM(Outstanding_Amount) FROM invoice), 2) AS Total_Outstanding;
  
  
  
  -- Query 13: Year-wise total expense 
-- Which year had higher total expenses?

SELECT Year,
       ROUND(SUM(Amount), 2) AS Total_Expense
FROM expense
GROUP BY Year
ORDER BY Year;


-- Query 14: Year-wise total revenue
-- Which year recorded the highest revenue?

SELECT Year,
       ROUND(SUM(Revenue_Amount), 2) AS Total_Revenue
FROM revenue
GROUP BY Year
ORDER BY Year;


-- Query 15: Quarter-wise total expense
-- Which quarter recorded the highest expense?

SELECT Year, Quarter,
       ROUND(SUM(Amount), 2) AS Total_Expense
FROM expense
GROUP BY Year, Quarter
ORDER BY Year, Quarter;


-- Query 16: Budget utilization percentage
-- What percentage of the total budget was spent?

SELECT
    b.Total_Budget,
    e.Total_Expense,
    ROUND(
        e.Total_Expense * 100 / NULLIF(b.Total_Budget, 0), 2
    ) AS Budget_Utilization_Percent
FROM
    (SELECT SUM(Budget_Amount) AS Total_Budget FROM budget) b
CROSS JOIN
    (SELECT SUM(Amount) AS Total_Expense FROM expense) e;
    
    
    -- Query 17: Top 10 highest expense transactions
-- Which transactions have the highest expense amounts?

SELECT Expense_ID, Date, Department_ID, Amount
FROM expense
ORDER BY Amount DESC
LIMIT 10;
  
  
  
  -- Query 18: Department-wise budget variance
-- Which department exceeded its allocated budget the most?

SELECT
    b.Department_ID,
    ROUND(b.Total_Budget, 2) AS Total_Budget,
    ROUND(e.Total_Expense, 2) AS Total_Expense,
    ROUND(e.Total_Expense - b.Total_Budget, 2) AS Variance
FROM (
    SELECT Department_ID, SUM(Budget_Amount) AS Total_Budget
    FROM budget
    GROUP BY Department_ID
) b
JOIN (
    SELECT Department_ID, SUM(Amount) AS Total_Expense
    FROM expense
    GROUP BY Department_ID
) e
ON b.Department_ID = e.Department_ID
ORDER BY Variance DESC;


-- Query 19: Invoice category-wise collection rate
-- Which category has the lowest collection percentage?

SELECT
    Invoice_Category,
    ROUND(SUM(Invoice_Amount), 2) AS Total_Billed,
    ROUND(SUM(Paid_Amount), 2) AS Total_Paid,
    ROUND(
        SUM(Paid_Amount) * 100 /
        NULLIF(SUM(Invoice_Amount), 0), 2
    ) AS Collection_Percent
FROM invoice
WHERE Payment_Status <> 'Cancelled'
GROUP BY Invoice_Category
ORDER BY Collection_Percent ASC;



-- Query 20: Month-on-month expense growth
-- How much did expenses change compared to the previous month?

WITH monthly AS (
  SELECT
    DATE_FORMAT(Date, '%Y-%m') AS Expense_Month,
    SUM(Amount) AS Total_Expense
  FROM expense
  GROUP BY Expense_Month
),
changes AS (
  SELECT
    Expense_Month,
    Total_Expense,
    LAG(Total_Expense) OVER (ORDER BY Expense_Month) AS Previous_Expense
  FROM monthly
)
SELECT
  Expense_Month,
  ROUND(Total_Expense, 2) AS Total_Expense,
  ROUND((Total_Expense - Previous_Expense) * 100
        / NULLIF(Previous_Expense, 0), 2) AS Change_Percent
FROM changes
ORDER BY Expense_Month;


-- Query 21: Budget overrun frequency by year
-- How many months exceeded the budget in each year?

WITH monthly_expense AS (
    SELECT Year, Month, SUM(Amount) AS Total_Expense
    FROM expense
    GROUP BY Year, Month
),
monthly_budget AS (
    SELECT Year, Month, SUM(Budget_Amount) AS Total_Budget
    FROM budget
    GROUP BY Year, Month
)
SELECT
    e.Year,
    COUNT(*) AS Months_Compared,
    SUM(
        CASE
            WHEN e.Total_Expense > b.Total_Budget THEN 1
            ELSE 0
        END
    ) AS Over_Budget_Months
FROM monthly_expense e
JOIN monthly_budget b
    ON e.Year = b.Year
    AND e.Month = b.Month
GROUP BY e.Year
ORDER BY e.Year;
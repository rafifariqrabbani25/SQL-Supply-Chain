WITH First_Order AS (
    SELECT
        Customer_Id,
        MIN(shipping_date_DateOrders)                                       AS First_Order_Date,
        DATEFROMPARTS(YEAR(MIN(shipping_date_DateOrders)),
                      MONTH(MIN(shipping_date_DateOrders)), 1)              AS Cohort_Month
    FROM DataCoSupplyChain.dbo.DataCoSupplyChainDataset
    GROUP BY Customer_Id
),
Orders_Monthly AS (
    SELECT
        d.Customer_Id,
        DATEFROMPARTS(YEAR(d.shipping_date_DateOrders),
                      MONTH(d.shipping_date_DateOrders), 1)                 AS Order_Month,
        f.Cohort_Month
    FROM DataCoSupplyChain.dbo.DataCoSupplyChainDataset d
    INNER JOIN First_Order f ON d.Customer_Id = f.Customer_Id
),
Cohort_Data AS (
    SELECT
        Cohort_Month,
        Order_Month,
        DATEDIFF(MONTH, Cohort_Month, Order_Month)            AS Month_Number,
        COUNT(DISTINCT Customer_Id)                           AS Active_Customers
    FROM Orders_Monthly
    GROUP BY Cohort_Month, Order_Month
)
SELECT
    Cohort_Month,
    Month_Number,
    Active_Customers,
    FIRST_VALUE(Active_Customers) OVER (
        PARTITION BY Cohort_Month
        ORDER BY Month_Number
    )                                                         AS Cohort_Size,
    ROUND(Active_Customers * 100.0 /
        FIRST_VALUE(Active_Customers) OVER (
            PARTITION BY Cohort_Month
            ORDER BY Month_Number
        ), 2)                                                 AS Retention_Rate_Pct
FROM Cohort_Data
ORDER BY Cohort_Month, Month_Number;
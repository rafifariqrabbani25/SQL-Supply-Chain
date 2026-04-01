WITH RFM_Base AS (
    SELECT
        Customer_Id,
        CONCAT(Customer_Fname, ' ', Customer_Lname)      AS Nama_Lengkap,
        DATEDIFF(DAY, MAX(shipping_date_DateOrders), GETDATE()) AS Recency,
        COUNT(DISTINCT Order_Id)                          AS Frequency,
        SUM(Sales_per_customer)                           AS Monetary
    FROM DataCoSupplyChain.dbo.DataCoSupplyChainDataset
    GROUP BY Customer_Id, Customer_Fname, Customer_Lname
),
RFM_Score AS (
    SELECT *,
        NTILE(5) OVER (ORDER BY Recency DESC)    AS R_Score,
        NTILE(5) OVER (ORDER BY Frequency ASC) AS F_Score,
        NTILE(5) OVER (ORDER BY Monetary ASC)  AS M_Score
    FROM RFM_Base
),
RFM_Segment AS (
    SELECT *,
        CONCAT(R_Score, F_Score, M_Score) AS RFM_Code,
        CASE
            WHEN R_Score >= 4 AND F_Score >= 4 AND M_Score >= 4 THEN 'Champion'
            WHEN R_Score >= 3 AND F_Score >= 3                  THEN 'Loyal Customer'
            WHEN R_Score >= 4 AND F_Score <= 2                  THEN 'New Customer'
            WHEN R_Score <= 2 AND F_Score >= 3                  THEN 'At Risk'
            WHEN R_Score <= 2 AND F_Score <= 2                  THEN 'Lost'
            ELSE                                                     'Potential'
        END AS Segment
    FROM RFM_Score
)
SELECT
    Nama_Lengkap,
    Recency, Frequency, Monetary,
    R_Score, F_Score, M_Score,
    RFM_Code, Segment
FROM RFM_Segment
ORDER BY Monetary DESC;
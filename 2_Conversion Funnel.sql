WITH Akses AS (
    SELECT
        Product,
        COUNT(*)                                      AS Total_Akses,
        COUNT(DISTINCT ip)                            AS Unique_Visitor
    FROM DataCoSupplyChain.dbo.tokenized_access_logs
    GROUP BY Product
),
Penjualan AS (
    SELECT
        Product_Name,
        COUNT(DISTINCT Order_Id)                      AS Total_Order,
        SUM(Sales_per_customer)                       AS Total_Revenue
    FROM DataCoSupplyChain.dbo.DataCoSupplyChainDataset
    WHERE Order_Status NOT IN ('CANCELED', 'SUSPECTED_FRAUD')
    GROUP BY Product_Name
),
Funnel AS (
    SELECT
        a.Product,
        a.Total_Akses,
        a.Unique_Visitor,
        ISNULL(p.Total_Order, 0)                      AS Total_Order,
        ISNULL(p.Total_Revenue, 0)                    AS Total_Revenue,
        CASE
            WHEN a.Unique_Visitor > 0
            THEN ROUND(
                ISNULL(p.Total_Order, 0) * 100.0 / a.Unique_Visitor, 2)
            ELSE 0
        END                                            AS Conversion_Rate_Pct
    FROM Akses a
    LEFT JOIN Penjualan p ON a.Product = p.Product_Name
)
SELECT *,
    CASE
        WHEN Conversion_Rate_Pct >= 10 THEN 'High Converter'
        WHEN Conversion_Rate_Pct >= 5  THEN 'Medium Converter'
        WHEN Conversion_Rate_Pct > 0   THEN 'Low Converter'
        ELSE 'No Sale'
    END AS Conversion_Label
FROM Funnel
ORDER BY Conversion_Rate_Pct DESC;
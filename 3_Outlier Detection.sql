WITH Stats AS (
    SELECT
        AVG(TRY_CAST(Benefit_per_order AS FLOAT))    AS Mean_Benefit,
        STDEV(TRY_CAST(Benefit_per_order AS FLOAT))  AS StdDev_Benefit
    FROM DataCoSupplyChain.dbo.DataCoSupplyChainDataset
),
Labeled AS (
    SELECT
        d.Order_Id,
        d.Customer_Fname,
        d.Customer_Lname,
        d.Product_Name,
        TRY_CAST(d.Benefit_per_order AS FLOAT)       AS Benefit_per_order,
        s.Mean_Benefit,
        s.StdDev_Benefit,
        ABS(TRY_CAST(d.Benefit_per_order AS FLOAT) - s.Mean_Benefit)
            / NULLIF(s.StdDev_Benefit, 0)            AS Z_Score
    FROM DataCoSupplyChain.dbo.DataCoSupplyChainDataset d
    CROSS JOIN Stats s
)
SELECT *,
    CASE
        WHEN Z_Score > 3 THEN 'Extreme Outlier'
        WHEN Z_Score > 2 THEN 'Outlier'
        ELSE 'Normal'
    END AS Anomaly_Label
FROM Labeled
WHERE Z_Score > 2
ORDER BY Z_Score DESC;
-- =============================================
-- STEP 1: Audit all data quality issues
-- =============================================
SELECT 'NULL Order_Zipcode' AS Issue, COUNT(*) AS Row_Count
FROM DataCoSupplyChain.dbo.DataCoSupplyChainDataset 
WHERE Order_Zipcode IS NULL

UNION ALL

SELECT 'NULL Product_Description', COUNT(*)
FROM DataCoSupplyChain.dbo.DataCoSupplyChainDataset 
WHERE Product_Description IS NULL

UNION ALL

SELECT 'Extreme negative Benefit (< -500)', COUNT(*)
FROM DataCoSupplyChain.dbo.DataCoSupplyChainDataset 
WHERE TRY_CAST(Benefit_per_order AS FLOAT) < -500

UNION ALL

SELECT 'Shipping real = 0 but status is Late Delivery', COUNT(*)
FROM DataCoSupplyChain.dbo.DataCoSupplyChainDataset
WHERE Days_for_shipping_real = 0
  AND Delivery_Status = 'Late delivery'

UNION ALL

SELECT 'Duplicate Order_Id', COUNT(*) - COUNT(DISTINCT Order_Id)
FROM DataCoSupplyChain.dbo.DataCoSupplyChainDataset

UNION ALL

SELECT 'Unrecognized Order_Status', COUNT(*)
FROM DataCoSupplyChain.dbo.DataCoSupplyChainDataset
WHERE Order_Status NOT IN (
    'COMPLETE','PENDING','CLOSED','PENDING_PAYMENT',
    'CANCELED','PROCESSING','SUSPECTED_FRAUD','ON_HOLD','PAYMENT_REVIEW'
);
GO

-- =============================================
-- STEP 2: Fix NULL values in Order_Zipcode
-- =============================================
UPDATE DataCoSupplyChain.dbo.DataCoSupplyChainDataset
SET Order_Zipcode = '00000'
WHERE Order_Zipcode IS NULL;
GO

-- =============================================
-- STEP 3: Remove duplicate Order_Id rows
-- =============================================
WITH Dedup AS (
    SELECT *,
        ROW_NUMBER() OVER (
            PARTITION BY Order_Id
            ORDER BY (SELECT NULL)
        ) AS rn
    FROM DataCoSupplyChain.dbo.DataCoSupplyChainDataset
)
DELETE FROM Dedup WHERE rn > 1;
GO

-- =============================================
-- STEP 4: Verify cleaning results
-- =============================================
SELECT
    COUNT(*)                                               AS Total_Rows,
    SUM(CASE WHEN Order_Zipcode IS NULL THEN 1 END)       AS Remaining_NULL_Zipcode,
    COUNT(DISTINCT Order_Id)                               AS Unique_Order_Id
FROM DataCoSupplyChain.dbo.DataCoSupplyChainDataset;
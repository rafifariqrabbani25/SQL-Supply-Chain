WITH Customer_Products AS (
    SELECT DISTINCT
        Customer_Id,
        Product_Name
    FROM DataCoSupplyChain.dbo.DataCoSupplyChainDataset
    WHERE Order_Status NOT IN ('CANCELED', 'SUSPECTED_FRAUD')
),
Product_Pairs AS (
    SELECT
        a.Product_Name AS Produk_A,
        b.Product_Name AS Produk_B,
        COUNT(DISTINCT a.Customer_Id) AS Jumlah_Pelanggan_Bersama
    FROM Customer_Products a
    INNER JOIN Customer_Products b
        ON a.Customer_Id = b.Customer_Id
        AND a.Product_Name < b.Product_Name  -- hindari duplikat pasangan
    GROUP BY a.Product_Name, b.Product_Name
),
Total_Customers AS (
    SELECT COUNT(DISTINCT Customer_Id) AS Total
    FROM DataCoSupplyChain.dbo.DataCoSupplyChainDataset
)
SELECT
    pp.Produk_A,
    pp.Produk_B,
    pp.Jumlah_Pelanggan_Bersama,
    ROUND(pp.Jumlah_Pelanggan_Bersama * 100.0 / tc.Total, 2) AS Support_Pct
FROM Product_Pairs pp
CROSS JOIN Total_Customers tc
WHERE pp.Jumlah_Pelanggan_Bersama > 1
ORDER BY pp.Jumlah_Pelanggan_Bersama DESC;
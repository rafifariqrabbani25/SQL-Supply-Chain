WITH Hourly AS (
    SELECT
        Product,
        Hour,
        COUNT(*) AS Akses
    FROM DataCoSupplyChain.dbo.tokenized_access_logs
    GROUP BY Product, Hour
),
Ranked AS (
    SELECT *,
        RANK() OVER (PARTITION BY Hour ORDER BY Akses DESC) AS Rank_Per_Jam
    FROM Hourly
),
Top_Per_Hour AS (
    SELECT Hour, Product AS Produk_Terpopuler, Akses
    FROM Ranked
    WHERE Rank_Per_Jam = 1
),
Traffic_Summary AS (
    SELECT
        Hour,
        COUNT(*)                                             AS Total_Akses,
        COUNT(DISTINCT ip)                                   AS Unique_IP,
        COUNT(DISTINCT Product)                              AS Jumlah_Produk_Diakses
    FROM DataCoSupplyChain.dbo.tokenized_access_logs
    GROUP BY Hour
)
SELECT
    ts.Hour,
    ts.Total_Akses,
    ts.Unique_IP,
    ts.Jumlah_Produk_Diakses,
    tp.Produk_Terpopuler,
    tp.Akses AS Akses_Produk_Terpopuler,
    CASE
        WHEN ts.Total_Akses >= 5 THEN 'Peak Hour'
        WHEN ts.Total_Akses >= 3 THEN 'Normal Hour'
        ELSE 'Off-Peak'
    END AS Traffic_Label
FROM Traffic_Summary ts
LEFT JOIN Top_Per_Hour tp ON ts.Hour = tp.Hour
ORDER BY ts.Total_Akses DESC;
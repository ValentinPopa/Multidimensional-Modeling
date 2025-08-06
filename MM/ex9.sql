CREATE OR REPLACE VIEW avg_sales_by_region_year AS
SELECT
    g.region_id,
    g.region_name,
    t.year_id,
    t.year_name,
    AVG(s.sales) AS avg_sales
FROM
    sales_fact s
    JOIN time_dim t ON s.month_id = t.month_id
    JOIN geography_dim g ON s.state_province_id = g.state_province_id
WHERE
    t.year_name IN ('CY2012', 'CY2013', 'CY2014')
GROUP BY
    g.region_id,
    g.region_name,
    t.year_id,
    t.year_name;
SELECT
    region_name,
    year_name,
    sales,
    predicted_sales_2024
FROM
    (
        SELECT
            g.region_name,
            t.year_name,
            s.sales,
            -- Utilizăm clauza MODEL pentru a face predicția pentru 2024
            sales * 1.20 AS predicted_sales_2024
        FROM
            avg_sales_by_region_year s
            MODEL
                PARTITION BY (region_id)
                DIMENSION BY (year_id)
                MEASURES (avg_sales)
                RULES (
                    predicted_sales_2024[year_id = '2024'] = AVG(avg_sales)(year_id IN ('2012', '2013', '2014')) * 1.20
                )
    )
ORDER BY
    region_name,
    year_name;

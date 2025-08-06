CREATE OR REPLACE ANALYTIC VIEW sales_av
USING sales_fact
DIMENSION BY ( 
   time_attr_dim KEY month_id REFERENCES month_id HIERARCHIES (time_hier DEFAULT),
   product_attr_dim  KEY category_id REFERENCES category_id HIERARCHIES (product_hier DEFAULT),
   geography_attr_dim KEY state_province_id REFERENCES state_province_id HIERARCHIES (geography_hier DEFAULT)
)
MEASURES (
  sales FACT sales,
  sales_year_to_date AS (SUM(sales) OVER (HIERARCHY time_hier BETWEEN UNBOUNDED PRECEDING AND CURRENT MEMBER WITHIN ANCESTOR AT LEVEL YEAR))
)
DEFAULT MEASURE SALES;
WITH sales_data AS (
  SELECT
    time_hier.year_name        AS year_name,
    time_hier.member_name      AS time_hier,
    geography_hier.member_name AS geography_hier,
    sales,
    sales_year_to_date
  FROM
    sales_av HIERARCHIES (
      time_hier,
      geography_hier)
  WHERE
    time_hier.level_name = 'MONTH'
    AND year_name IN ('CY2014', 'CY2015')
    AND geography_hier.member_name = 'Canada'
),
sales_with_prev_year AS (
  SELECT
    sd.*,
    LAG(sd.sales, 12) OVER (PARTITION BY sd.geography_hier ORDER BY sd.time_hier) AS sales_prev_year
  FROM
    sales_data sd
)
SELECT
  year_name,
  time_hier,
  geography_hier,
  sales,
  sales_year_to_date,
  sales_prev_year,
  CASE
    WHEN sales_prev_year = 0 THEN NULL
    ELSE ROUND(((sales - sales_prev_year) / sales_prev_year) * 100, 2)
  END AS sales_growth_percentage
FROM
  sales_with_prev_year
ORDER BY
  year_name,
  geography_hier,
  time_hier;
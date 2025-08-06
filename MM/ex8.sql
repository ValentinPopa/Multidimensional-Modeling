CREATE OR REPLACE ANALYTIC VIEW sales_av
USING sales_fact
DIMENSION BY  ( 
   time_attr_dim KEY month_id REFERENCES month_id HIERARCHIES (time_hier DEFAULT),
   product_attr_dim  KEY category_id REFERENCES category_id HIERARCHIES (product_hier DEFAULT),
   geography_attr_dim KEY state_province_id REFERENCES state_province_id HIERARCHIES (geography_hier DEFAULT)
   )
MEASURES
 (sales FACT sales,
  sales_3_period_moving_total AS (SUM(sales) OVER (HIERARCHY time_hier BETWEEN 2 PRECEDING AND
  CURRENT MEMBER WITHIN LEVEL)), 
  sales_3_period_moving_avg AS (AVG(sales) OVER (HIERARCHY time_hier BETWEEN 2 PRECEDING AND 
  CURRENT MEMBER WITHIN LEVEL))
    )
DEFAULT MEASURE sales;

SELECT
  time_hier.year_name        AS year_name,
  time_hier.member_name      AS time_hier,
  geography_hier.member_name AS geography_hier,
  sales,
  sales_3_period_moving_total,
  ROUND(sales_3_period_moving_avg,2)  AS sales_3_period_moving_avg
FROM
  sales_av HIERARCHIES (
    time_hier,
    geography_hier)
WHERE
  time_hier.level_name in ('MONTH')
  AND year_name in ('CY2015')
  AND geography_hier.member_name = 'North America'
ORDER BY
  geography_hier.hier_order,
  time_hier.hier_order;

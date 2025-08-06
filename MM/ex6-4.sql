SELECT
  time_hier,
  geography_hier,
  sales,
  prev_month_sales,
  last_year_sales_same_month,
  percent_change_prev_month,
  percent_change_last_year_month

FROM (
  SELECT 
    time_hier.member_name AS time_hier,
    geography_hier.member_name AS geography_hier,
    sales,
    sales_prior_period AS prev_month_sales,
    sales_prior_year_same_month AS last_year_sales_same_month
    FROM
  sales_av HIERARCHIES (
    time_hier,
    geography_hier)
WHERE
  time_hier.level_name in ('MONTH')
  AND year_name in ('CY2014','CY2015')
  AND geography_hier.member_name = 'North America'
)
MODEL
  PARTITION BY (geography_hier)
  DIMENSION BY (time_hier)
  MEASURES (sales, prev_month_sales, last_year_sales_same_month, 
            0 AS percent_change_prev_month, 0 AS percent_change_last_year_month)
  RULES AUTOMATIC ORDER (
    percent_change_prev_month[ANY] = ROUND((sales[CV()] - prev_month_sales[CV()]) / prev_month_sales[CV()] * 100, 2),
    percent_change_last_year_month[ANY] = ROUND((sales[CV()] - last_year_sales_same_month[CV()]) / last_year_sales_same_month[CV()] * 100, 2)
  )
ORDER BY
  geography_hier,
  time_hier;

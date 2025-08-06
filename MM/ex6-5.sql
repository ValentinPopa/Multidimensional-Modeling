SELECT  
  time_hier,
  geography_hier,
  sales_current_quarter,
  sales_prior_quarter,
  sales_prior_year_same_quarter,
  percent_change_prev_qtr,
  percent_change_last_year_qtr
FROM (
SELECT
    time_hier.year_name AS year_name,
    time_hier.member_name AS time_hier,
    geography_hier.member_name AS geography_hier,
    sales AS sales_current_quarter,
    sales_prior_period AS sales_prior_quarter,
    sales_prior_year_same_quarter AS sales_prior_year_same_quarter
FROM
    sales_av HIERARCHIES (
        time_hier,
        geography_hier
    )
WHERE
    time_hier.level_name IN ('QUARTER')
    AND time_hier.year_name IN ('CY2014', 'CY2015')
    AND geography_hier.member_name = 'North America'
)
MODEL
  PARTITION BY (geography_hier)
  DIMENSION BY (time_hier)
  MEASURES (sales_current_quarter, sales_prior_quarter, sales_prior_year_same_quarter, 
            0 AS percent_change_prev_qtr, 0 AS percent_change_last_year_qtr)
  RULES AUTOMATIC ORDER (
    percent_change_prev_qtr[ANY] = ROUND((sales_current_quarter[CV()] - sales_prior_quarter[CV()]) / sales_prior_quarter[CV()] * 100, 2),
    percent_change_last_year_qtr[ANY] = ROUND((sales_current_quarter[CV()] - sales_prior_year_same_quarter[CV()]) / sales_prior_year_same_quarter[CV()] * 100, 2)
  )
ORDER BY
  geography_hier,
  time_hier;

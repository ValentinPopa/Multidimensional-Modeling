WITH TotalRegionalSales AS (
  SELECT 
    product_hier.member_name AS product_name,
    SUM(sales) AS total_sales
  FROM sales_av HIERARCHIES (
    time_hier,
    product_hier,
    geography_hier
  )
  WHERE 
    time_hier.member_name = 'CY2013'
    AND product_hier.level_name = 'DEPARTMENT'
    AND geography_hier.parent_unique_name = '[REGION].&[EUROPE]'
  GROUP BY 
    product_hier.member_name
)
SELECT 
  time_hier.member_name AS year,
  product_hier.member_name AS product,
  geography_hier.member_name AS country,
  sales AS product_sales,
  trs.total_sales AS total_sales_per_region,
  ROUND((sales / trs.total_sales) * 100,2) AS sales_percentage_per_region
FROM 
  sales_av HIERARCHIES (
    time_hier,
    product_hier,
    geography_hier
  )
JOIN TotalRegionalSales trs
ON product_hier.member_name = trs.product_name
WHERE 
  time_hier.member_name = 'CY2013'
  AND product_hier.level_name = 'DEPARTMENT'
  AND geography_hier.parent_unique_name = '[REGION].&[EUROPE]'
ORDER BY 
  time_hier.hier_order,
  geography_hier.hier_order,
  product_hier.hier_order;
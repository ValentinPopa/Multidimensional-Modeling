CREATE OR REPLACE ANALYTIC VIEW sales_av
USING sales_fact
DIMENSION BY (
    time_attr_dim KEY month_id REFERENCES month_id HIERARCHIES (time_hier DEFAULT),
    geography_attr_dim KEY state_province_id REFERENCES state_province_id HIERARCHIES (geography_hier DEFAULT)
)
MEASURES (
    sales FACT sales
        CLASSIFICATION caption VALUE 'Sales'
        CLASSIFICATION description VALUE 'Sales'
        CLASSIFICATION format_string VALUE '$999,999,999,999.99',
    sales_prior_period AS
        (LAG(SALES) OVER (HIERARCHY time_hier OFFSET 1))
            CLASSIFICATION caption VALUE 'Sales Prior Period'
            CLASSIFICATION description VALUE 'Sales Prior_Period'
            CLASSIFICATION format_string VALUE '$999,999,999,999.99',
    sales_prior_year_same_month AS
        (LAG(SALES) OVER (HIERARCHY time_hier OFFSET 12))
            CLASSIFICATION caption VALUE 'Sales Prior Year Same Month'
            CLASSIFICATION description VALUE 'Sales Prior_Year_Same_Month'
            CLASSIFICATION format_string VALUE '$999,999,999,999.99',
    sales_prior_year_same_quarter AS
        (LAG(SALES) OVER (HIERARCHY time_hier OFFSET 4))
            CLASSIFICATION caption VALUE 'Sales Prior Year Same Quarter'
            CLASSIFICATION description VALUE 'Sales Prior_Year_Same_Quarter'
            CLASSIFICATION format_string VALUE '$999,999,999,999.99'
);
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
ORDER BY
    geography_hier.hier_order,
    time_hier.hier_order;

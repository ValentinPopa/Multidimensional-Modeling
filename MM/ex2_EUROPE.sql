WITH rank_by_region AS (
    SELECT
        time_hier.member_name        AS an,
        product_hier.member_name     AS produs,
        geography_hier.member_name   AS regiune,
        sales                        AS vanzari
    FROM
        sales_av HIERARCHIES (
            time_hier,
            product_hier,
            geography_hier
        )
    WHERE
        time_hier.member_name = 'CY2014'
        AND product_hier.level_name = 'DEPARTMENT'
        AND geography_hier.level_name = 'REGION'
)

SELECT
    produs,
    regiune,
    RANK() OVER (PARTITION BY produs ORDER BY vanzari DESC) AS r_rank,
    vanzari
FROM
    rank_by_region
ORDER BY 1, 3;


WITH rank_by_region AS (
    SELECT
        time_hier.member_name        AS an,
        product_hier.member_name     AS produs,
        geography_hier.member_name   AS regiune,
        sales                        AS vanzari
    FROM
        sales_av HIERARCHIES (
            time_hier,
            product_hier,
            geography_hier
        )
    WHERE
        time_hier.member_name = 'CY2014'
        AND product_hier.level_name = 'DEPARTMENT'
        AND geography_hier.level_name = 'REGION'
)

SELECT
    produs,
    regiune,
    RANK() OVER (PARTITION BY produs ORDER BY vanzari DESC) AS r_rank,
    vanzari
FROM
    rank_by_region
ORDER BY 3, 4;

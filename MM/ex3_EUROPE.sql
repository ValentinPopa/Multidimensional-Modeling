WITH FrantaVanzariAnuale AS (
  SELECT 
    geography_hier.member_name AS tara,
    time_hier.member_name AS an,
    SUM(sales) AS vanzari_anuale,
    sales_prior_period AS vanzari_an_precedent
  FROM 
    sales_av HIERARCHIES (
      time_hier,
      geography_hier
    )
  WHERE 
    geography_hier.member_name = 'France'  
    AND time_hier.level_name = 'YEAR'  
  GROUP BY 
    geography_hier.member_name,
    time_hier.member_name,
    sales_prior_period
)

SELECT 
  tara,
  an,
  vanzari_anuale,
  vanzari_an_precedent,
  CASE
    WHEN vanzari_an_precedent IS NULL THEN NULL
    ELSE ROUND(((vanzari_anuale - vanzari_an_precedent) / vanzari_an_precedent) * 100, 2)
  END AS procent_de_crestere_descrestere
FROM 
  FrantaVanzariAnuale
ORDER BY 
  an;

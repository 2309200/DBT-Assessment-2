{{ config(materialized='table', schema='DIM') }}
WITH src AS (
  SELECT DISTINCT
    TRIM(city) AS City
  FROM {{ ref('stg_matches') }}
  WHERE city IS NOT NULL
)
SELECT
  {{ dbt_utils.generate_surrogate_key(['City']) }} AS CityId,
  City,
  CURRENT_TIMESTAMP() AS CreatedAt,
  CURRENT_TIMESTAMP() AS UpdatedAt
FROM src
WHERE City IS NOT NULL

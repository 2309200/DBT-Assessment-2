
{{ config(materialized='table', schema='DIM') }}

WITH src AS (
  SELECT DISTINCT
    TRIM(season::string) AS Session     
  FROM {{ ref('stg_matches') }}
  WHERE season IS NOT NULL
)

SELECT
  {{ dbt_utils.generate_surrogate_key(['Session']) }} AS SessionId,

  Session,
  CURRENT_TIMESTAMP() AS CreatedAt,
  CURRENT_TIMESTAMP() AS UpdatedAt
FROM src

{{ config(materialized='table', schema='DIM') }}
WITH src AS (
  SELECT DISTINCT
    TRIM(venue) AS Venue
  FROM {{ ref('stg_matches') }}
  WHERE venue IS NOT NULL
)
SELECT
  {{ dbt_utils.generate_surrogate_key(['Venue']) }} AS VenueId,
  Venue,
  CURRENT_TIMESTAMP() AS CreatedAt,
  CURRENT_TIMESTAMP() AS UpdatedAt
FROM src
WHERE Venue IS NOT NULL

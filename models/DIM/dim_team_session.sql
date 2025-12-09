{{ config(materialized='table', schema='DIM') }}
WITH team_season_pairs AS (
  SELECT
    INITCAP(TRIM(team1))        AS TeamName,
    TRIM(season::string)        AS Session
  FROM {{ ref('stg_matches') }}
  WHERE team1 IS NOT NULL AND season IS NOT NULL
  UNION ALL
  SELECT
    INITCAP(TRIM(team2))        AS TeamName,
    TRIM(season::string)        AS Session
  FROM {{ ref('stg_matches') }}
  WHERE team2 IS NOT NULL AND season IS NOT NULL
),
dedup AS (
  SELECT DISTINCT TeamName, Session
  FROM team_season_pairs
  WHERE TeamName IS NOT NULL AND Session IS NOT NULL
)
SELECT
  {{ dbt_utils.generate_surrogate_key(['TeamName']) }}    AS TeamId,
  {{ dbt_utils.generate_surrogate_key(['Session']) }}     AS SessionId,
  {{ dbt_utils.generate_surrogate_key(['TeamName','Session']) }} AS id,

  CURRENT_TIMESTAMP() AS CreatedAt,
  CURRENT_TIMESTAMP() AS UpdatedAt
FROM dedup

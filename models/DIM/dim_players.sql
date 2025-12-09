
{{ config(materialized='table', schema='DIM') }}

WITH src AS (
  SELECT batter AS player_name
  FROM {{ ref('stg_ball_by_ball') }}
  WHERE batter IS NOT NULL

  UNION
  SELECT bowler AS player_name
  FROM {{ ref('stg_ball_by_ball') }}
  WHERE bowler IS NOT NULL

  UNION
  SELECT player_name
  FROM {{ ref('stg_player_lineup') }}
  WHERE player_name IS NOT NULL
),

players AS (
  SELECT DISTINCT
    INITCAP(player_name) AS PlayerName   
  FROM src
)

SELECT
  {{ dbt_utils.generate_surrogate_key(['LOWER(PlayerName)']) }} AS PlayerId,
  PlayerName,
  CURRENT_TIMESTAMP() AS CreatedAt,
  CURRENT_TIMESTAMP() AS UpdatedAt
FROM players
WHERE PlayerName IS NOT NULL

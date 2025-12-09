
{{ config(materialized='table', schema='DIM') }}

WITH teams_from_matches AS (
  SELECT INITCAP(TRIM(team1)) AS TeamName
  FROM {{ ref('stg_matches') }}
  WHERE team1 IS NOT NULL

  UNION

  SELECT INITCAP(TRIM(team2)) AS TeamName
  FROM {{ ref('stg_matches') }}
  WHERE team2 IS NOT NULL
),

teams_from_balls AS (
  SELECT INITCAP(TRIM(batting_team)) AS TeamName
  FROM {{ ref('stg_ball_by_ball') }}
  WHERE batting_team IS NOT NULL
),

all_teams AS (
  SELECT TeamName FROM teams_from_matches
  UNION
  SELECT TeamName FROM teams_from_balls
)

SELECT
  {{ dbt_utils.generate_surrogate_key(['TeamName']) }} AS TeamID,

  TeamName,
  CURRENT_TIMESTAMP() AS CreatedAt,
  CURRENT_TIMESTAMP() AS UpdatedAt
FROM (
  SELECT DISTINCT TeamName
  FROM all_teams
)
WHERE TeamName IS NOT NULL

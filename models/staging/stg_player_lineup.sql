
-- models/staging/stg_player_lineup.sql
{{ config(materialized='view', schema='STAGING') }}

WITH team1 AS (
  SELECT
    m.match_id,
    INITCAP(p.value::string) AS player_name,  -- normalize case for joins
    m.team1                  AS team_name
  FROM {{ ref('stg_matches') }} m,
       LATERAL FLATTEN(INPUT => m.team1_players_json) p
),
team2 AS (
  SELECT
    m.match_id,
    INITCAP(p.value::string) AS player_name,
    m.team2                  AS team_name
  FROM {{ ref('stg_matches') }} m,
       LATERAL FLATTEN(INPUT => m.team2_players_json) p
)
SELECT * FROM team1
UNION ALL
SELECT * FROM team2

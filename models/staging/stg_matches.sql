
{{ config(materialized='view', schema='STAGING') }}

SELECT
  ID::number                                   AS match_id,
  INITCAP(TRIM(City))                          AS city,
  TRY_TO_DATE(Date)                            AS match_date,
  Season::string                               AS season,          -- handles '2020/21'
  INITCAP(TRIM(MatchNumber))                   AS match_number,

  INITCAP(TRIM(Team1))                         AS team1,
  INITCAP(TRIM(Team2))                         AS team2,
  INITCAP(TRIM(Venue))                         AS venue,

  INITCAP(TRIM(TossWinner))                    AS toss_winner,
  INITCAP(TRIM(TossDecision))                  AS toss_decision,
  NULLIF(TRIM(SuperOver), 'NA')                AS super_over,
  INITCAP(TRIM(WinningTeam))                   AS winning_team,
  INITCAP(TRIM(WonBy))                         AS won_by,
  NULLIF(TRIM(Margin), 'NA')                   AS margin,
  NULLIF(TRIM(method), 'NA')                   AS method,

  INITCAP(TRIM(Player_of_Match))               AS player_of_match,
  INITCAP(TRIM(Umpire1))                       AS umpire1,
  INITCAP(TRIM(Umpire2))                       AS umpire2,

  -- Convert python-like lists to JSON for FLATTEN()
  TRY_PARSE_JSON(REPLACE(Team1Players, '''', '\"')) AS team1_players_json,
  TRY_PARSE_JSON(REPLACE(Team2Players, '''', '\"')) AS team2_players_json

FROM {{ source('raw','IPL_MATCHES_2008_2022') }}

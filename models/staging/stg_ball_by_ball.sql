
{{ config(materialized='view', schema='STAGING') }}

SELECT
  -- identifiers
  ID::number                                   AS match_id,
  innings::number                              AS innings,
  overs::number                                AS over_number,
  ballnumber::number                           AS ball_in_over,

  -- actors
  INITCAP(TRIM(batter))                        AS batter,
  INITCAP(TRIM(bowler))                        AS bowler,
  INITCAP(TRIM("non-striker"))                 AS non_striker,      -- ← FIX: quote the hyphenated column

  -- event details
  NULLIF(TRIM(extra_type), 'NA')               AS extra_type,
  batsman_run::number                          AS batsman_run,
  extras_run::number                           AS extras_run,
  total_run::number                            AS total_run,
  non_boundary::number                         AS non_boundary,
  isWicketDelivery::number                     AS is_wicket_delivery,
  INITCAP(TRIM(player_out))                    AS player_out,
  NULLIF(TRIM(kind), 'NA')                     AS dismissal_kind,
  INITCAP(TRIM(fielders_involved))             AS fielders_involved,

  -- team context
  INITCAP(TRIM(BattingTeam))                   AS batting_team

FROM {{ source('raw','IPL_BALL_BY_BALL_2008_2022') }}


{{ config(materialized='table', schema='FACT') }}

with base as (
    select
        b.match_id,
        b.bowler                         as player_name,
        b.batting_team                   as batting_team,
        b.batsman_run,
        b.extras_run,
        b.extra_type,
        b.non_boundary,
        b.is_wicket_delivery,
        b.player_out,
        b.dismissal_kind
    from {{ ref('stg_ball_by_ball') }} b
    where b.bowler is not null
      and b.batting_team is not null
),
fielding as (
    select
        ba.*,
        m.team1,
        m.team2,
        case
            when ba.batting_team = m.team1 then m.team2
            when ba.batting_team = m.team2 then m.team1
            else null
        end as fielding_team
    from base ba
    join {{ ref('stg_matches') }} m
      on ba.match_id = m.match_id
),
events as (
    select
        match_id,
        player_name,
        fielding_team,
        (batsman_run
          + case when extra_type in ('wides','noballs') then coalesce(extras_run,0) else 0 end
        ) as runs_conceded,
        case when extra_type in ('wides','noballs') then 0 else 1 end as is_legal_ball,
        case when batsman_run = 4 and non_boundary = 0 then 1 else 0 end as is_four_conceded,
        case when batsman_run = 6 then 1 else 0 end as is_six_conceded,
        case
          when is_wicket_delivery = 1
           and dismissal_kind not in ('run out','retired hurt','obstructing the field')
          then 1 else 0
        end as is_wicket_to_bowler
    from fielding
),
agg as (
    select
        player_name,
        fielding_team as team_name,

        sum(runs_conceded)                                        as TotalRuns,
        sum(is_legal_ball) / 6.0                                  as TotalOvers,   
        sum(is_six_conceded)                                      as TotalSixes,
        sum(is_four_conceded)                                     as TotalFours,
        sum(is_wicket_to_bowler)                                  as TotalWickets
    from events
    group by 1,2
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['player_name']) }}           as PlayerID,
        {{ dbt_utils.generate_surrogate_key(['team_name'])   }}           as TeamID,
        {{ dbt_utils.generate_surrogate_key(['player_name','team_name']) }} as Id,

        TotalRuns,
        TotalOvers,
        TotalSixes,
        TotalFours,
        TotalWickets,
        {{ bowling_average('TotalRuns', 'TotalWickets') }}                as BowlingAverage,

        current_timestamp() as CreatedAt,
        current_timestamp() as UpdatedAt
    from agg
)

select * from final

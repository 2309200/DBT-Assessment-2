
{{ config(materialized='table', schema='FACT') }}

with base as (
    select
        match_id,
        batter        as player_name,
        batting_team  as team_name,
        batsman_run,
        non_boundary,
        is_wicket_delivery,
        player_out,
        extra_type,
        case when extra_type = 'wides' then 0 else 1 end as is_legal_ball,
        case when batsman_run = 4 and non_boundary = 0 then 1 else 0 end as is_four,
        case when batsman_run = 6 then 1 else 0 end as is_six,
        case when is_wicket_delivery = 1 and player_out = batter then 1 else 0 end as is_batter_out
    from {{ ref('stg_ball_by_ball') }}
    where batter is not null
      and batting_team is not null
),
per_match as (
    select
        match_id,
        player_name,
        team_name,
        sum(batsman_run) as runs_in_match
    from base
    group by 1,2,3
),

thresholds as (
    select
        player_name,
        team_name,
        sum(case when runs_in_match between 50 and 99 then 1 else 0 end) as Fifties,
        sum(case when runs_in_match >= 100 then 1 else 0 end)            as Hundereds  
    from per_match
    group by 1,2
),

totals as (
    select
        player_name,
        team_name,
        sum(batsman_run)                                   as TotalRuns,
        sum(case when is_legal_ball = 1 then 1 else 0 end) as TotalBallFaced,
        sum(is_six)                                        as TotalSixes,
        sum(is_four)                                       as TotalFours,
        sum(is_batter_out)                                 as Outs
    from base
    group by 1,2
),

joined as (
    select
        t.player_name,
        t.team_name,
        t.TotalRuns,
        t.TotalBallFaced,
        t.TotalSixes,
        t.TotalFours,
        coalesce(th.Fifties, 0)   as Fifties,
        coalesce(th.Hundereds, 0) as Hundereds,
        t.Outs
    from totals t
    left join thresholds th
      on th.player_name = t.player_name
     and th.team_name   = t.team_name
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['player_name']) }}         as PlayerID,
        {{ dbt_utils.generate_surrogate_key(['team_name'])   }}         as TeamID,
        {{ dbt_utils.generate_surrogate_key(['player_name','team_name']) }} as Id,

        TotalRuns,
        TotalBallFaced,
        TotalSixes,
        TotalFours,
        Fifties,
        Hundereds,
        {{ batting_average('TotalRuns', 'Outs') }} as BattingAverage,

        current_timestamp() as CreatedAt,
        current_timestamp() as UpdatedAt
    from joined
)

select * from final


{% macro bowling_average(runs_conceded, wickets) -%}
    case
      when {{ wickets }} > 0 then {{ runs_conceded }}::float / {{ wickets }}
      else null
    end
{%- endmacro %}

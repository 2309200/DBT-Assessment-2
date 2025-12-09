
{% macro batting_average(total_runs, outs) -%}
    case
      when {{ outs }} > 0 then {{ total_runs }}::float / {{ outs }}
      else null
    end
{%- endmacro %}

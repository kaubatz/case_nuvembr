{# Chave de data no formato aaaammdd #}
{% macro data_key(coluna) -%}
    cast(strftime({{ coluna }}, '%Y%m%d') as integer)
{%- endmacro %}

{# Usa o nome do schema como configurado; o padrão do dbt criaria stg_intermediate #}
{% macro generate_schema_name(custom_schema_name, node) -%}
    {{ custom_schema_name or target.schema }}
{%- endmacro %}

{% macro cast_decimal(coluna, precisao=18, escala=2) -%}

    try_cast({{ coluna }} as decimal({{ precisao }}, {{ escala }}))

{%- endmacro %}
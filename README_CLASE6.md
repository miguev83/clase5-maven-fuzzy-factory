# Clase 6 - Calidad de datos con dbt

## Proyecto

Continuación del proyecto Maven Fuzzy Factory de la Clase 5.
Los datos provienen de MySQL, se cargaron mediante Airbyte
y se transforman en MotherDuck con dbt.

## Pruebas implementadas

- Pruebas genéricas: unique, not_null y accepted_values.
- Tres pruebas de dbt-expectations para precio, costo y
  cantidad de artículos de los pedidos.
- Dos pruebas singulares:
  - assert_positive_revenue
  - assert_refund_not_above_order

La segunda prueba singular identifica pedidos con importes
nulos o reembolsos superiores al precio de la orden.

## Resultado de dbt build

- 6 modelos materializados como vistas.
- 4 modelos materializados como tablas.
- 24 pruebas de datos.
- Resultado: PASS=34, WARN=0, ERROR=0, SKIP=0.

## Documentación y DAG

La documentación se generó con dbt docs generate.

![DAG de la Clase 6](github_cap3.png)

## Autor

Miguel Ángel Vera

# Clase 7 — Integración y orquestación de datos de comercio electrónico

**Autor:** Miguel Ángel Vera
**Estado:** avance documentado. La validación del dashboard y los filtros está pendiente.

## Resumen

Se implementó una canalización de datos de Olist que integra MySQL, Airbyte, MotherDuck, dbt, Prefect y Metabase. Este trabajo continúa la arquitectura y las pruebas realizadas en las clases 5 y 6 con Maven Fuzzy Factory. La clase 7 emplea el conjunto de datos Olist, de comercio electrónico brasileño [1]. Se verificó una sincronización de seis tablas con 448.440 registros y una ejecución coordinada de Airbyte y dbt en Prefect. El dashboard está en construcción.

## I. Introducción y objetivo

Las clases 5 y 6 produjeron modelos dbt, documentación y pruebas para Maven Fuzzy Factory. Esta etapa aplica la misma secuencia de extracción, carga, transformación y validación a un conjunto distinto, incorporando orquestación y visualización. El objetivo es construir una solución reproducible y mostrar evidencia verificable de cada etapa.

## II. Fuente y arquitectura

Se usaron seis archivos de Olist para pedidos, clientes, artículos, pagos, productos y traducción de categorías [1]. Los datos se importaron a MySQL 8.4 en Docker. Airbyte sincronizó las tablas con MotherDuck. El destino observado fue airbyte_curso.main, con nombres que comienzan por olist_. Aunque se configuró un espacio de nombres personalizado en Airbyte, las tablas se verificaron en main. Las transformaciones se materializaron en clase7_olist_staging y clase7_olist_marts.

Los conteos de origen y destino coincidieron: 99.441 pedidos, 99.441 clientes, 112.650 artículos, 103.886 pagos, 32.951 productos y 71 traducciones. Son 448.440 registros en total. Los datos son históricos y no deben presentarse como ventas actuales.

## III. Modelado y calidad

El proyecto dbt contiene seis modelos staging y dos marts. fct_orders tiene una fila por pedido, y fct_order_items una fila por artículo. Para evitar multiplicar importes, los artículos y pagos se agregan por pedido antes de unirse a fct_orders. Las pruebas de dbt incluyen unicidad, valores no nulos y dos pruebas singulares sobre artículos y valores no negativos [2].

El comando dbt build terminó con PASS=22, WARN=0 y ERROR=0. Se ejecutaron seis vistas, dos tablas y 14 pruebas. La documentación y el gráfico de linaje se generaron con dbt Docs. Esta evidencia corresponde al momento de ejecución indicado, no garantiza resultados futuros.

## IV. Orquestación y visualización

El flujo de Prefect inicia la sincronización de Airbyte, espera a que finalice y ejecuta dbt build [3]. La ejecución sincere-vulture finalizó en estado Completed, con dos tareas completadas. El trabajo Airbyte 49 terminó correctamente y dbt volvió a registrar PASS=22. Al cerrar el proceso se observó un ConnectionResetError en Windows, después del estado Completed. Es recomendable comprobar si vuelve a ocurrir.

En Metabase se inició un dashboard con pedidos mensuales, pedidos por región y una pregunta de análisis regional. El Sudeste representa 68,65 % de los 99.441 pedidos en la visualización observada. La vista regional incluye todos los estados de pedido. Los pagos pueden incluir flete. El dataset finaliza en 2018 y los extremos de la serie deben interpretarse con cautela [1]. Algunas tarjetas visibles parecen corresponder a datos de ejemplo y deben verificarse antes de la entrega.

**Pendiente de verificación:** confirmar cinco visualizaciones de Olist y dos filtros conectados y funcionales, sustituir o retirar las tarjetas ajenas al caso y capturar el dashboard final. Las pantallas localhost solo pueden verse en el equipo local. El profesor puede revisar el código, el informe y las capturas del repositorio.

## V. Conclusiones

La sincronización, los modelos y la ejecución coordinada se comprobaron con evidencias. Los conteos en MySQL y MotherDuck coinciden y las 14 pruebas de dbt pasaron. La entrega requiere completar y verificar la capa de visualización antes de afirmar que se cumple toda la consigna.

## Evidencias

- [Airbyte y seis flujos sincronizados](evidencias/airbyte.png)
- [Resultado dbt build](evidencias/dbt_build.png)
- [Gráfico de linaje dbt](evidencias/dag_dbt.png)
- [Flujo de Prefect completado](evidencias/prefect.png)
- [Dashboard en construcción](evidencias/dashboard_avance.png)

## Referencias

[1] Olist, “Brazilian E-Commerce Public Dataset,” Kaggle. https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce
[2] dbt Labs, “Add data tests to your DAG.” https://docs.getdbt.com/docs/build/data-tests
[3] Prefect, “Flows.” https://www.prefect.io/docs/v3/concepts/flows
[4] Metabase, “Introduction to dashboards.” https://www.metabase.com/docs/latest/dashboards/introduction
[5] Airbyte, “MotherDuck destination connector.” https://docs.airbyte.com/integrations/destinations/motherduck

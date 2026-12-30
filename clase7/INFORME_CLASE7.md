# Clase 7 — Integración y orquestación de datos de comercio electrónico

**Facultad:** Facultad Politécnica, Universidad Nacional de Asunción
**Programa:** Maestría en Inteligencia Artificial y Análisis de Datos
**Asignatura:** Introducción a la Integración de Datos C26 G1
**Profesor:** Prof. Rodrigo Parra M.Sc.
**Autor:** Miguel Ángel Vera
**Estado:** informe final con alcance de verificación indicado.

## Resumen

Se integró el conjunto brasileño de comercio electrónico Olist con MySQL, Airbyte, MotherDuck, dbt, Prefect y Metabase [1]. El proyecto continúa las prácticas de modelado y calidad de las clases 5 y 6. Se comprobaron seis tablas sincronizadas, 448.440 registros, ocho modelos dbt y 14 pruebas. Prefect completó la sincronización y dbt build. El dashboard reúne cinco preguntas de Olist y dos filtros; se verificó su aplicación combinada en una de las tarjetas.

## I. Introducción y objetivo

En las clases 5 y 6 se construyeron modelos y pruebas dbt para Maven Fuzzy Factory. Esta tarea aplica los conceptos a Olist, con una secuencia ELT y orquestación. Se eligió Olist por sus datos de pedidos, clientes, artículos, productos y pagos, adecuados para el modelado relacional y el análisis del comercio electrónico. Los datos son históricos y su cobertura no representa ventas actuales [1].

## II. Extracción y carga

Se cargaron seis CSV en una base MySQL 8.4 aislada en Docker. Airbyte sincronizó los flujos a MotherDuck. La consulta de verificación situó las tablas en airbyte_curso.main, aunque se había solicitado un espacio de nombres personalizado. Los modelos dbt utilizan la ubicación observada. El sistema anterior de Maven continúa siendo una práctica separada.

Los conteos coincidieron en MySQL y MotherDuck: 99.441 pedidos, 99.441 clientes, 112.650 artículos, 103.886 pagos, 32.951 productos y 71 traducciones de categorías. La suma es 448.440 filas. La sincronización se configuró con Full Refresh y Overwrite, por lo que vuelve a cargar las tablas de destino seleccionadas.

## III. Transformación y calidad

Se construyeron seis modelos staging y dos marts en clase7_olist_staging y clase7_olist_marts. fct_orders conserva una fila por pedido y fct_order_items una fila por artículo. Para evitar duplicar importes, los pagos y artículos se agregan por pedido antes de unirse en fct_orders.

dbt build terminó con PASS=22, WARN=0 y ERROR=0. El total comprende seis vistas, dos tablas y 14 pruebas. Se probaron unicidad, valores no nulos, importes no negativos y unicidad de artículos por pedido. dbt Docs generó el catálogo y el gráfico de linaje [2]. La consigna cita main_staging y main_marts; aquí se usaron esquemas separados con nombres de clase 7.

## IV. Orquestación y dashboard

Prefect coordinó la sincronización de Airbyte y, al recibir el estado exitoso, ejecutó dbt build [3]. La ejecución sincere-vulture terminó en Completed con dos tareas. El trabajo de Airbyte 49 concluyó correctamente y dbt volvió a registrar PASS=22. Al finalizar apareció un ConnectionResetError de Windows después del estado Completed, cuya recurrencia no se ha comprobado.

En Metabase se muestran pedidos por mes, región, estado del pedido, valor de artículos por categoría y un análisis regional de pedidos y entregas [4]. Se configuraron filtros de fecha de compra y estado del cliente. En la tarjeta de región se verificó BA y noviembre de 2017 con 250 pedidos en Nordeste, frente a 3.380 pedidos con BA sin fecha. No se comprobó que todas las tarjetas respondan a ambos filtros. Las capturas anteriores aún muestran dos preguntas de ejemplo; su retirada del dashboard final queda por verificar.

## V. Interpretación y conclusiones

La ejecución confirma el recorrido desde MySQL hasta MotherDuck y la transformación posterior. Las pruebas aprobadas respaldan las comprobaciones implementadas, sin garantizar todas las propiedades de calidad. Los totales de pago pueden incluir flete y el recuento de pedidos incluye todos sus estados. No debe inferirse causalidad ni presentar datos históricos como actuales. Los modelos, capturas y resultados son consultables en el repositorio. Prefect y Metabase son locales y sus direcciones localhost no están disponibles para el profesor.

## Evidencias

- [Airbyte y seis flujos sincronizados](evidencias/airbyte.png)
- [Resultado dbt build](evidencias/dbt_build.png)
- [Gráfico de linaje dbt](evidencias/dag_dbt.png)
- [Flujo Prefect completado](evidencias/prefect.png)
- [Parte superior del dashboard](evidencias/dashboard_superior.png)
- [Visualizaciones de Olist y tarjetas de ejemplo](evidencias/dashboard_visualizaciones.png)
- [Prueba conjunta de filtros para BA y noviembre de 2017](evidencias/dashboard_filtros.png)

## Referencias

[1] Olist, “Brazilian E-Commerce Public Dataset,” Kaggle. https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce

[2] dbt Labs, “Add data tests to your DAG.” https://docs.getdbt.com/docs/build/data-tests

[3] Prefect, “Flows.” https://www.prefect.io/docs/v3/concepts/flows

[4] Metabase, “Introduction to dashboards.” https://www.metabase.com/docs/latest/dashboards/introduction

[5] Airbyte, “MotherDuck destination connector.” https://docs.airbyte.com/integrations/destinations/motherduck

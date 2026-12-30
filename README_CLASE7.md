# Clase 7 — Integración y orquestación con Olist

Esta entrega continúa las clases [5](README_CLASE5.md) y [6](README_CLASE6.md) con un conjunto de comercio electrónico distinto.

- [Informe IEEE en PDF](clase7/Informe_IEEE_Clase_7_Olist.pdf)
- [Informe en Markdown y evidencias](clase7/INFORME_CLASE7.md)
- [Proyecto dbt](clase7/dbt_olist/)
- [Flujo de Prefect](clase7/prefect_olist.py)
- [Scripts de carga y validación MySQL](clase7/mysql/)

La ejecución de Prefect terminó correctamente y dbt build registró PASS=22, con 8 modelos y 14 pruebas. En la captura disponible del dashboard se identifican tres visualizaciones de Olist. Queda pendiente verificar las cinco visualizaciones y los dos filtros solicitados, así como retirar o identificar las tarjetas de ejemplo.

Las capturas son evidencias estáticas. Prefect, Metabase y dbt Docs funcionan localmente y sus direcciones localhost no son accesibles desde otro equipo.

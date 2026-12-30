# Clase 7 — Integración y orquestación con Olist

Esta entrega continúa las clases [5](README_CLASE5.md) y [6](README_CLASE6.md) con un conjunto de comercio electrónico distinto.

- [Informe IEEE en PDF](clase7/Informe_IEEE_Clase_7_Olist.pdf)
- [Informe en Markdown y evidencias](clase7/INFORME_CLASE7.md)
- [Guion para la presentación en video](clase7/GUION_VIDEO_CLASE7.md)
- [Proyecto dbt](clase7/dbt_olist/)
- [Flujo de Prefect](clase7/prefect_olist.py)
- [Scripts de carga y validación MySQL](clase7/mysql/)

Prefect terminó en estado Completed y dbt build registró PASS=22, con ocho modelos y 14 pruebas. Se muestran cinco visualizaciones de Olist y dos filtros. La prueba conjunta para BA y noviembre de 2017 se verificó en la tarjeta de región. La conexión de ambos filtros a todas las tarjetas y la retirada de las tarjetas de ejemplo no se verificaron en las capturas disponibles.

Las capturas son evidencias estáticas. Prefect, Metabase y dbt Docs funcionan localmente y sus direcciones localhost no son accesibles desde otro equipo. El proyecto usa los esquemas clase7_olist_staging y clase7_olist_marts.

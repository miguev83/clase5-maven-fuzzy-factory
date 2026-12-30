# Clase 7 — Integración, orquestación y visualización de datos de Olist

**Facultad:** Facultad Politécnica, Universidad Nacional de Asunción<br />
**Programa:** Maestría en Inteligencia Artificial y Análisis de Datos<br />
**Asignatura:** Introducción a la Integración de Datos C26 G1<br />
**Profesor:** Prof. Rodrigo Parra M.Sc.<br />
**Estudiante:** Miguel Ángel Vera<br />
**Tema:** Orquestación y visualización: del dato crudo al dashboard

Este proyecto integra datos históricos de comercio electrónico brasileño, desde archivos CSV hasta un tablero de análisis. Utiliza MySQL, Airbyte, MotherDuck, dbt, Prefect y Metabase. La entrega está documentada para que pueda revisarse sin acceder a las aplicaciones instaladas en el equipo del estudiante.

## Guía de lectura

1. [Documentación completa: desarrollo y capturas paso a paso](clase7/DOCUMENTACION_COMPLETA.md).
2. [Diccionario de datos y relaciones](clase7/DICCIONARIO_DATOS.md).
3. [Informe final de cuatro páginas](clase7/Informe_final_Clase7_4_paginas.pdf), [documentación ampliada en PDF](clase7/Informe_ampliado_Clase7_Olist.pdf), [informe breve en PDF](clase7/Informe_IEEE_Clase_7_Olist.pdf) y [versión Markdown del informe breve](clase7/INFORME_CLASE7.md).
4. [Guion para la presentación en video](clase7/GUION_VIDEO_CLASE7.md).
5. [Proyecto dbt](clase7/dbt_olist/), [flujo de Prefect](clase7/prefect_olist.py) y [scripts MySQL](clase7/mysql/).

## Recorrido de los datos

CSV Olist → MySQL en Docker → Airbyte → MotherDuck → dbt → Metabase. Prefect coordina Airbyte y dbt.

Se seleccionaron seis tablas del conjunto Olist, con **448.440 registros** en total. El resultado de dbt build fue **PASS=22**: seis vistas, dos tablas y 14 pruebas. Prefect registró una ejecución completada. El dashboard contiene cinco visualizaciones de Olist y filtros de fecha y estado del cliente; su combinación se comprobó en la tarjeta de pedidos por región.

![Prueba de los filtros en el dashboard](clase7/evidencias/etapas/15_filtros_combinados.png)

La imagen muestra 250 pedidos de Bahía (BA) para noviembre de 2017, correspondientes a la región Nordeste. Las pruebas y sus límites se explican en la [documentación completa](clase7/DOCUMENTACION_COMPLETA.md#8-pruebas-del-dashboard-y-alcance).

## Sobre la revisión

Los archivos y capturas del repositorio constituyen la evidencia de la entrega. Las direcciones localhost utilizadas durante el desarrollo corresponden al equipo del estudiante y no son necesarias para que el profesor revise esta documentación. Los datos son históricos; los resultados describen ese conjunto, no ventas actuales.

Esta clase continúa los trabajos de [Clase 5](README_CLASE5.md) y [Clase 6](README_CLASE6.md), que utilizaron Maven Fuzzy Factory; la Clase 7 utiliza un conjunto diferente, [Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce).

# Guion para video — Clase 7: integración de datos de comercio electrónico

**Duración sugerida:** 4 a 6 minutos. Usar las capturas del repositorio o las aplicaciones abiertas. Los datos y los resultados corresponden a una ejecución histórica.

## 1. Presentación y relación con las clases anteriores

Buenos días, profesor. Soy Miguel Ángel Vera. Presento el trabajo de la clase 7, que integra extracción, carga, transformación, calidad de datos, orquestación y visualización.

Este proyecto continúa lo realizado en las clases 5 y 6 con Maven Fuzzy Factory. En esta ocasión utilicé Olist para aplicar la misma metodología a otro conjunto de comercio electrónico.

## 2. Por qué elegí Olist

Elegí el conjunto Brazilian E-Commerce Public Dataset de Olist porque tiene información histórica relacionada de pedidos, clientes, artículos, productos y pagos. Esa estructura permite practicar relaciones entre tablas, identificar el nivel de detalle y responder preguntas comerciales, por ejemplo cuántos pedidos recibe cada región y cómo cambia la cantidad de pedidos por mes.

También ayuda a explicar una precaución: un pedido puede tener varios artículos y varios pagos. Si los uno directamente sin agrupar, puedo multiplicar filas y duplicar importes.

**Mostrar:** archivos CSV o el esquema en MySQL. Aclarar que son datos históricos de Brasil y no representan ventas actuales.

## 3. Origen y sincronización con Airbyte

Primero importé seis archivos CSV a una base MySQL ejecutada en Docker. Configuré en Airbyte una fuente de solo lectura y una conexión hacia MotherDuck.

En Airbyte seleccioné los seis flujos y el modo de actualización completa con reemplazo. En cada sincronización se vuelven a cargar las tablas de destino seleccionadas. La ejecución que verifiqué terminó correctamente.

En MotherDuck confirmé que las tablas se encontraban en airbyte_curso.main y comparé las cantidades con MySQL. Los seis conteos coincidieron, con 448.440 filas entre todas las tablas.

**Mostrar:** estado de los seis flujos y consulta de conteos. No mostrar credenciales.

## 4. Transformación y pruebas con dbt

En dbt declaré las fuentes y desarrollé seis modelos de staging. Después construí dos tablas analíticas: fct_orders, con una fila por pedido, y fct_order_items, con una fila por artículo.

En fct_orders agregué artículos y pagos por pedido antes de unirlos. Esto permite calcular métricas de pedido evitando la multiplicación por relaciones uno a muchos.

Ejecuté dbt build. El resultado fue PASS=22, con seis vistas, dos tablas y 14 pruebas. Las pruebas revisan claves, valores nulos y reglas sobre artículos. También generé la documentación y el gráfico de linaje.

**Mostrar:** resumen de dbt build y DAG. Explicar que las pruebas verifican las reglas implementadas y no todos los posibles problemas.

## 5. Coordinación con Prefect

Prefect coordina el orden de trabajo. Primero inicia una sincronización de Airbyte y consulta su estado. Cuando Airbyte termina exitosamente, ejecuta dbt build. Si Airbyte falla, el flujo no debe continuar con la transformación.

La ejecución registrada como sincere-vulture terminó en Completed. Airbyte completó el trabajo 49 y luego dbt volvió a pasar las pruebas. Al cierre apareció un error de conexión de Windows después de registrarse Completed. Conviene seguir observando si se repite.

**Mostrar:** línea de tiempo de Prefect con las dos tareas y el resultado de dbt.

## 6. Dashboard y filtros

En Metabase preparé cinco visualizaciones de Olist: pedidos por mes, pedidos por región, análisis regional de pedidos y entregas, pedidos por estado del pedido y valor de artículos por categoría.

Agregué filtros de fecha de compra y estado del cliente. Para comprobarlos en la tarjeta de región elegí BA y noviembre de 2017. El resultado fue 250 pedidos en Nordeste. Sin fecha y con BA seleccionado fueron 3.380 pedidos. Las tarjetas SQL necesitan tener sus variables enlazadas. En la evidencia disponible, la prueba combinada se verificó en la tarjeta de región. Debo comprobar la respuesta de las demás tarjetas y que las tarjetas de ejemplo estén retiradas antes de mostrar la versión final.

**Mostrar:** dashboard, filtros y resultado de prueba. Identificar las visualizaciones que sí responden a cada filtro.

## 7. Cierre

El proyecto demuestra un proceso reproducible desde el origen MySQL hasta las tablas analíticas y la visualización. Los conteos, las pruebas y la ejecución en Prefect permiten revisar las etapas realizadas. El repositorio contiene el informe, el código y las evidencias para su verificación.

**Enlace para el profesor:** https://github.com/miguev83/clase5-maven-fuzzy-factory/blob/main/README_CLASE7.md

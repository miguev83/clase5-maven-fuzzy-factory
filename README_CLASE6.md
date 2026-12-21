\# Clase 6 — Calidad de datos con dbt



\## Proyecto



Continuación del proyecto Maven Fuzzy Factory desarrollado

en la Clase 5. Los datos provienen de MySQL, se cargaron

mediante Airbyte y se transforman en MotherDuck con dbt.



\## Pruebas implementadas



\- Pruebas genéricas nativas, incluidas `unique`, `not\_null`

&#x20; y `accepted\_values`.

\- Tres pruebas de `dbt-expectations` para comprobar el precio,

&#x20; el costo y la cantidad de artículos de los pedidos.

\- Dos pruebas singulares:

&#x20; - `assert\_positive\_revenue`

&#x20; - `assert\_refund\_not\_above\_order`



La segunda prueba singular identifica pedidos con importes

nulos o con reembolsos superiores al precio de la orden.



\## Resultado de dbt build



La ejecución completa finalizó correctamente:



\- 6 modelos materializados como vistas.

\- 4 modelos materializados como tablas.

\- 24 pruebas de datos.

\- Resultado total: `PASS=34`, `WARN=0`, `ERROR=0`, `SKIP=0`.



\## Documentación y DAG



La documentación se generó con `dbt docs generate`.

El gráfico siguiente muestra las fuentes, los modelos y

las dos pruebas singulares.



!\[DAG de la Clase 6](github\_cap3.png)



\## Autor



Miguel Ángel Vera


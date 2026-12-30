# Documentación completa — Proyecto Olist, Clase 7

**Facultad:** Facultad Politécnica, Universidad Nacional de Asunción<br />
**Programa:** Maestría en Inteligencia Artificial y Análisis de Datos<br />
**Asignatura:** Introducción a la Integración de Datos<br />
**Profesor:** Prof. Rodrigo Parra M.Sc.<br />
**Estudiante:** Miguel Angel Vera<br />
**Tema de la clase:** Orquestación y visualización

## 1. Consigna, objetivo y elección del conjunto de datos

La captura inicial de la tarea indica la conexión MySQL–MotherDuck, los modelos dbt, el flujo Prefect y un dashboard con al menos cinco visualizaciones y dos filtros. La documentación que sigue muestra las etapas y las pruebas disponibles.

![Consigna original de la Clase 7](evidencias/etapas/00_consigna_clase7.png)

El objetivo fue desarrollar un recorrido de integración de datos, desde una fuente relacional hasta un tablero de indicadores, incorporando transformaciones, pruebas y orquestación. Se eligió [Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) porque relaciona pedidos, clientes, productos, artículos y pagos, y permite formular preguntas de negocio: ¿en qué regiones se compra más?, ¿cómo cambian los pedidos en el tiempo? y ¿qué categorías acumulan más valor?

Olist contiene datos históricos, principalmente de 2016 a 2018. Sus resultados no representan necesariamente la situación actual del comercio brasileño. En clases anteriores se trabajó con Maven Fuzzy Factory; para esta clase se utilizó Olist como una fuente distinta.

## 2. Arquitectura y responsabilidades

| Etapa | Herramienta | Función en el proyecto |
|---|---|---|
| Preparación | CSV de Olist | Fuente histórica y archivos de entrada. |
| Base de origen | MySQL 8.4 en Docker | Almacena las seis tablas seleccionadas. |
| Integración | Airbyte | Copia las tablas de MySQL al destino. |
| Almacén analítico | MotherDuck | Conserva datos cargados y modelos analíticos. |
| Transformación y calidad | dbt | Construye staging y marts, y ejecuta pruebas. |
| Orquestación | Prefect | Coordina la sincronización y la ejecución de dbt. |
| Visualización | Metabase | Presenta preguntas, gráficos y filtros. |

CSV Olist → MySQL → Airbyte → MotherDuck → dbt staging → dbt marts → Metabase. Prefect coordina la ejecución de Airbyte y después dbt.

## 2.1 Preparación y puesta en funcionamiento del entorno

El trabajo se realizó en Windows con servicios locales y componentes en la nube. Docker se utilizó para ejecutar el MySQL de Olist en un contenedor y para el entorno de las aplicaciones locales. El contenedor de MySQL conservaba los datos mediante un volumen, de modo que la persistencia no dependiera únicamente de la vida del contenedor. Se preparó una base separada para esta práctica y se cargaron los CSV seleccionados.

Airbyte se utilizó como servicio local para crear y ejecutar la conexión entre MySQL y MotherDuck. El código auxiliar del flujo contempla el acceso a Airbyte mediante su API local y, en este entorno, una configuración local de Kubernetes a través de WSL. La evidencia muestra que la conexión y la sincronización funcionaron; no documenta todos los pasos de instalación inicial de Docker, WSL o Airbyte.

dbt se ejecutó como herramienta de línea de comandos desde un entorno Python del equipo, usando el proyecto `dbt_olist` y un perfil de conexión a MotherDuck. No es un servidor que deba permanecer levantado para que existan las tablas: se ejecuta para construir, probar o documentar los modelos. El token y otras credenciales se suministran mediante configuración del entorno y no se incluyen en este informe.

Prefect se utilizó con una interfaz local para observar las ejecuciones. El script del proyecto carga variables desde un archivo de configuración local, verifica que estén disponibles los recursos necesarios y coordina las tareas de Airbyte y dbt. Metabase, por su parte, se conectó a la base analítica y permitió construir y guardar las preguntas y el dashboard.

La secuencia práctica fue: disponer de Docker y los servicios locales; preparar y poblar MySQL; conectar Airbyte con MySQL y MotherDuck; ejecutar y verificar la carga; configurar y ejecutar dbt; ejecutar el flujo Prefect; y crear las visualizaciones y filtros en Metabase. Las capturas disponibles comprueban partes de esa secuencia; no demuestran que las aplicaciones se inicien automáticamente con Windows ni que se haya reproducido la instalación completa en otra máquina.


## 3. Carga inicial en MySQL

Se preparó MySQL 8.4 en un contenedor Docker aislado, con la base `olist_clase7` y una cuenta de lectura para la integración. Se seleccionaron seis archivos del conjunto y se importaron en tablas. La configuración utilizada en el equipo exponía MySQL localmente por el puerto 3307; es un dato de instalación local.

![Archivos de origen del proyecto Olist](evidencias/etapas/01_archivos_olist.png)

| Tabla MySQL | Contenido | Filas verificadas |
|---|---|---:|
| `olist_orders` | Pedidos y fechas del proceso | 99.441 |
| `olist_customers` | Identificadores y ubicación del cliente | 99.441 |
| `olist_order_items` | Artículos, vendedor, precio y flete | 112.650 |
| `olist_order_payments` | Formas e importes de pago | 103.886 |
| `olist_products` | Productos y características | 32.951 |
| `olist_category_translation` | Traducción de categorías | 71 |
| **Total** | **Seis tablas** | **448.440** |

Los scripts están en [mysql](mysql/) y las columnas y relaciones se describen en el [diccionario de datos](DICCIONARIO_DATOS.md). Las filas de distintas tablas representan entidades diferentes; la suma sirve para verificar el volumen, no para contar pedidos.

## 4. Integración con Airbyte y MotherDuck

Se configuró la fuente `MySQL_Olist_Clase7`, con conectividad al MySQL del equipo, y el destino MotherDuck. Los seis flujos se configuraron en **Full Refresh | Overwrite**: al ejecutar la sincronización, las tablas seleccionadas se vuelven a cargar en el destino. La programación observada fue manual; no se afirma que exista una ejecución automática periódica.

![Configuración de la fuente MySQL](evidencias/etapas/02_fuente_mysql.png)

La selección inicial muestra las seis tablas detectadas. En un paso intermedio apareció la advertencia de cursor faltante para el modo incremental; posteriormente se eligió Full Refresh | Overwrite para la carga registrada.

![Selección inicial de las tablas](evidencias/etapas/03a_seleccion_inicial_tablas.png)

![Advertencia de cursor en la configuración inicial](evidencias/etapas/03b_configuracion_inicial_cursor.png)

![Selección de tablas y modo de carga final](evidencias/etapas/03_tablas_modo_carga.png)

![Configuración de la conexión de Airbyte](evidencias/etapas/04_configuracion_conexion.png)

Aunque se planteó un espacio de nombres personalizado, la ubicación comprobada de los datos cargados fue `airbyte_curso.main.olist_*`. Se adaptó dbt a esa ubicación. Las capturas registran la sincronización y una consulta de conteos en MotherDuck; los conteos coincidieron con los de origen.

Antes de la primera ejecución, los seis flujos aparecían pendientes:

![Flujos pendientes antes de la sincronización](evidencias/etapas/04a_flujos_pendientes.png)

Luego de la ejecución se observaron sincronizados:

![Sincronización de Airbyte](evidencias/etapas/05_airbyte_sincronizado.png)

![Verificación de los conteos en MotherDuck](evidencias/etapas/06_conteos_motherduck.png)

También se revisaron los nombres y tipos de columnas cargadas, como base para el modelado:

![Consulta de columnas en MotherDuck](evidencias/etapas/06a_revision_columnas.png)

## 5. Transformación, modelo y pruebas con dbt

La capa `clase7_olist_staging` contiene seis vistas: `stg_orders`, `stg_customers`, `stg_order_items`, `stg_order_payments`, `stg_products` y `stg_category_translation`. Estas vistas organizan y preparan los datos de origen. La capa `clase7_olist_marts` contiene dos tablas:

- **`fct_orders`**: una fila por pedido, con cliente, estado y fechas, cantidad e importe de artículos, flete y pago.
- **`fct_order_items`**: una fila por artículo de pedido, adecuada para analizar productos y categorías.

Para evitar multiplicar importes cuando un pedido tiene varios artículos y varios pagos, `fct_orders` agrega cada conjunto por `order_id` antes de unirlo a los pedidos. El valor de pago puede incluir el flete; no debe sumarse nuevamente sin revisar el indicador.

La ejecución registrada de `dbt build` terminó con **PASS=22, WARN=0, ERROR=0 y SKIP=0**. Las 22 operaciones comprenden ocho modelos y **14 pruebas**, no 22 pruebas. Se comprobaron, entre otras propiedades, valores no nulos, unicidad y ausencia de importes negativos. Esto respalda las reglas implementadas, pero no demuestra por sí solo la calidad total de los datos.

![Resultado de dbt build](evidencias/etapas/07_dbt_build.png)

La documentación y el linaje se generaron con dbt Docs. El linaje permite seguir las dependencias entre tablas de origen, modelos staging y marts.

![Generación de dbt Docs](evidencias/etapas/08_dbt_docs_generate.png)

![Linaje de los modelos dbt](evidencias/etapas/09_grafico_linaje.png)

## 6. Orquestación con Prefect

El flujo `Clase 7 - Olist Airbyte dbt` coordina dos etapas: solicitar y esperar la sincronización de Airbyte y, ante su finalización exitosa, ejecutar `dbt build`. La ejecución observada `sincere-vulture` quedó en estado **Completed**; el trabajo 49 de Airbyte terminó correctamente y dbt volvió a registrar PASS=22.

![Ejecución del flujo de Prefect](evidencias/etapas/10_prefect_flujo.png)

Tras el estado Completed se observó un `ConnectionResetError` de Windows en el cierre. Su causa y recurrencia no fueron determinadas. El estado completado acredita la ejecución mostrada, no garantiza que futuras ejecuciones estén libres de errores.

El [flujo Prefect](prefect_olist.py), el [código auxiliar](ecommerce_pipeline_corregido.py) y el archivo de ejemplo de variables están en el repositorio. Para ejecutarlos en otro entorno es necesario adaptar rutas, servicios, credenciales y configuración; no se incluyen secretos. El flujo se ejecutó manualmente en la evidencia disponible.

## 7. Visualización en Metabase

La base `Ecommerce DWH` expone el esquema `clase7_olist_marts` y sus dos modelos. En Metabase se construyeron preguntas y se reunieron en un dashboard.

![Modelos analíticos Olist en Metabase](evidencias/etapas/11_metabase_modelos.png)

| Visualización Olist | Pregunta que ayuda a responder |
|---|---|
| Pedidos por mes | ¿Cómo evolucionó la cantidad de pedidos en el tiempo? |
| Pedidos por región de Brasil | ¿En qué región se concentraron los pedidos? |
| Análisis de pedidos y entregas por región | ¿Cómo se comparan métricas de pedidos, pagos y entregas por región? |
| Pedidos por estado del pedido | ¿Cuántos pedidos hay en cada estado, como `delivered` o `canceled`? |
| Valor de artículos por categoría | ¿Qué categorías acumulan mayor importe de artículos? |

En el análisis regional de varias series se representan medidas con unidades y escalas diferentes; conviene consultar sus etiquetas y, si se requiere una comparación más clara, separar los indicadores. «Estado del cliente» significa la unidad federativa de Brasil (por ejemplo, BA), mientras que «estado del pedido» describe su situación de procesamiento o entrega.

Para construir la serie temporal se seleccionó Fct Orders y se agrupó el recuento por mes de compra:

![Editor de la pregunta sobre pedidos](evidencias/etapas/11a_pregunta_pedidos.png)

![Evolución mensual de pedidos](evidencias/etapas/11b_evolucion_mensual.png)

![Parte superior del dashboard](evidencias/etapas/12_dashboard_superior.png)

![Otras visualizaciones del dashboard](evidencias/etapas/13_dashboard_inferior.png)

Las capturas también muestran `Product breakdown` y `Customer survey responses`, preguntas de ejemplo de Metabase. No son evidencia de los modelos Olist; su eliminación de la versión final no quedó comprobada en las imágenes disponibles.

## 8. Pruebas del dashboard y alcance

Se configuraron filtros de fecha de compra y estado del cliente. Las siguientes capturas muestran la selección del campo de fecha y la configuración del filtro de estado en el dashboard:

![Vinculación del filtro de fecha](evidencias/etapas/13a_filtro_fecha_configuracion.png)

![Configuración del filtro de estado del cliente](evidencias/etapas/13b_filtro_estado_configuracion.png)

La consulta de pedidos por región clasifica cada estado brasileño mediante `CASE` y cuenta pedidos. Con el filtro **BA** y sin fecha, la tarjeta mostró **3.380** pedidos en Nordeste. Con BA y el intervalo **1 al 30 de noviembre de 2017**, mostró **250**, también en Nordeste. El 100 % corresponde a la selección de BA y no a todos los pedidos de Brasil.

![Resultado para el estado BA sin fecha](evidencias/etapas/14_filtro_estado.png)

![Resultado con ambos filtros: BA y noviembre de 2017](evidencias/etapas/15_filtros_combinados.png)

![Consulta regional y filtro combinado en Metabase](evidencias/etapas/16_consulta_filtros.png)

La prueba acredita que ambos filtros afectaron a la tarjeta regional. Las capturas no demuestran que todas las demás tarjetas respondan a ambos filtros: para cada una debe revisarse su vinculación y probarse por separado. Tampoco se verificó en las capturas la retirada de las dos preguntas de ejemplo.

## 9. Revisión, reproducción y acceso

Para revisar la entrega no se necesita acceder al equipo del estudiante: el repositorio incluye código, capturas y el [informe final](Informe_IEEE_Clase_7_Olist.pdf). Las interfaces localhost de Metabase, Prefect y dbt Docs funcionaban en el equipo local y no constituyen enlaces accesibles desde otra computadora.

Para reproducir la solución en otro ambiente deben obtenerse los CSV de Olist, crear la base MySQL, configurar y ejecutar Airbyte hacia una cuenta autorizada de MotherDuck, adaptar el perfil dbt y las rutas y variables del flujo, ejecutar las pruebas y conectar Metabase. La configuración depende de las versiones y credenciales del entorno. La reproducción independiente no fue verificada como parte de estas capturas.

## 9.1 Componentes necesarios para una nueva ejecución

1. Tener operativos Docker y los servicios locales utilizados, incluida la instancia MySQL con sus datos. Verificar el estado de los servicios antes de ejecutar el flujo.
2. Comprobar que la conexión de Airbyte apunte al origen y destino autorizados. Una sincronización Full Refresh | Overwrite vuelve a cargar los flujos seleccionados.
3. Configurar el acceso a MotherDuck, el perfil del proyecto dbt y las variables necesarias. Las rutas locales del ejecutable dbt y de WSL incluidas en el código auxiliar deben adaptarse si cambia el equipo.
4. Ejecutar el flujo de Prefect solo cuando los servicios estén disponibles. El flujo espera la finalización exitosa de Airbyte antes de ejecutar `dbt build`.
5. Revisar el estado de ambas tareas, los resultados de dbt y las tarjetas y filtros de Metabase. Una ejecución futura debe verificarse de nuevo; las capturas corresponden a la ejecución realizada durante el trabajo.

Estas indicaciones describen dependencias y orden de trabajo. No constituyen una instalación automatizada ni sustituyen las instrucciones específicas de cada herramienta.


## 10. Referencias

- [Olist: Brazilian E-Commerce Public Dataset](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce).
- [Airbyte: conector de destino MotherDuck](https://docs.airbyte.com/integrations/destinations/motherduck).
- [dbt: pruebas de datos](https://docs.getdbt.com/docs/build/data-tests).
- [Prefect: flujos](https://www.prefect.io/docs/v3/concepts/flows).
- [Metabase: introducción a dashboards](https://www.metabase.com/docs/latest/dashboards/introduction).

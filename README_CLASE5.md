# Clase 5 – Proyecto dbt | Maven Fuzzy Factory

**Universidad Nacional de Asunción – Facultad Politécnica**  
**Maestría en Inteligencia Artificial y Análisis de Datos**  
**Alumno:** Miguel Ángel Vera  
**Proyecto:** Maven Fuzzy Factory

---

## 1. Introducción

El presente proyecto desarrolla un proceso de transformación de datos
mediante dbt (Data Build Tool), utilizando información del comercio
electrónico Maven Fuzzy Factory.

Los datos fueron extraídos desde MySQL mediante Airbyte y almacenados
en MotherDuck, donde se implementaron modelos analíticos organizados
en tres capas: Staging, Intermediate y Marts.

## 2. Objetivos

- Implementar un proyecto dbt organizado en tres capas.
- Transformar los datos extraídos mediante Airbyte.
- Integrar información de pedidos, sesiones, productos y reembolsos.
- Construir un modelo analítico One Big Table (OBT).
- Documentar las dependencias mediante dbt Docs.
- Versionar el proyecto mediante Git y GitHub.

## 3. Tecnologías utilizadas

| Tecnología | Función |
|---|---|
| MySQL | Base de datos de origen |
| Airbyte | Extracción y carga de datos |
| Docker Desktop | Ejecución del entorno de Airbyte |
| MotherDuck | Almacenamiento y procesamiento analítico |
| DuckDB | Motor de procesamiento SQL |
| dbt Core 1.12.7 | Transformación y modelado |
| dbt-duckdb 1.11.1 | Adaptador de conexión |
| Git y GitHub | Control de versiones |
| dbt Docs | Documentación y gráfico de linaje |

## 4. Arquitectura del proyecto
El proyecto utiliza una arquitectura ELT (Extract, Load, Transform).

```text
              MySQL
        Maven Fuzzy Factory
                │
                ▼
             Airbyte
       Extracción y carga
                │
                ▼
            MotherDuck
       airbyte_curso.main
          (6 tablas)
                │
                ▼
        ┌───────────────┐
        │    STAGING    │
        │   5 modelos   │
        └───────┬───────┘
                │
                ▼
        ┌───────────────┐
        │ INTERMEDIATE  │
        │   1 modelo    │
        └───────┬───────┘
                │
                ▼
        ┌───────────────┐
        │     MARTS     │
        │   4 modelos   │
        └───────┬───────┘
                │
                ▼
       Consultas analíticas
        e informes de BI
```

*Figura. Arquitectura conceptual del proyecto Maven Fuzzy Factory.*

El esquema representa las capas del proceso de transformación.
Las dependencias específicas entre los modelos se presentan
en el gráfico de linaje del apartado 11.


## 5. Configuración de las fuentes

El archivo `_sources.yml` declara la fuente raw correspondiente
a las seis tablas provenientes de la conexión MySQL.

- Base de datos: `airbyte_curso`
- Esquema: `main`
- Fuente dbt: `raw`

| Tabla de origen | Descripción |
|---|---|
| website_sessions | Sesiones de usuarios |
| website_pageviews | Páginas visitadas |
| products | Catálogo de productos |
| orders | Pedidos realizados |
| order_items | Artículos de cada pedido |
| order_item_refunds | Reembolsos procesados |

[Consultar configuración de fuentes](models/staging/_sources.yml)

### 5.1. Validación del volumen de datos

Se ejecutaron consultas SQL en MotherDuck para comprobar
la disponibilidad de los datos de origen.

| Tabla | Registros |
|---|---:|
| website_sessions | 472.871 |
| orders | 32.313 |
| order_items | 40.025 |

La validación de website_sessions identificó 472.871 registros
con identificadores únicos y sin valores nulos en website_session_id.

## 6. Modelado de datos

El proyecto contiene diez modelos distribuidos en tres capas.

### 6.1. Capa Staging

Esta capa prepara y estandariza los datos de origen mediante vistas SQL.

| Modelo | Descripción |
|---|---|
| stg_sessions | Normalización de sesiones y canales de tráfico |
| stg_orders | Preparación de pedidos e indicadores económicos |
| stg_order_items | Preparación de artículos y productos |
| stg_pageviews | Preparación de páginas visitadas |
| stg_refunds | Preparación de reembolsos |

**Materialización:** View.

Ejemplo de transformación utilizada en stg_sessions:

```sql
select
    website_session_id,
    created_at,
    user_id,
    coalesce(utm_source, 'direct') as utm_source,
    coalesce(utm_campaign, 'none') as utm_campaign,
    date_trunc('day', created_at) as session_date
from {{ source('raw', 'website_sessions') }}
```

La transformación asigna valores predeterminados cuando faltan
datos de origen o campaña y genera una columna de fecha para
facilitar el análisis temporal.

[Consultar modelos Staging](models/staging/)

### 6.2. Capa Intermediate

El modelo `int_orders_sessions` integra los pedidos con las
sesiones de navegación mediante el campo website_session_id.

**Materialización:** View.

Fragmento de la lógica implementada:

```sql
select
    o.*,
    s.utm_source,
    s.utm_campaign,
    s.device_type
from {{ ref('stg_orders') }} o
left join {{ ref('stg_sessions') }} s
    on o.website_session_id = s.website_session_id
```

La utilización de LEFT JOIN permite conservar los pedidos
que carecen de una sesión asociada.

[Consultar modelo Intermediate](models/intermediate/int_orders_sessions.sql)

### 6.3. Capa Marts

Esta capa contiene los modelos destinados al análisis de negocio.

| Modelo | Finalidad |
|---|---|
| obt_orders_enriched | Análisis integral de pedidos |
| fct_daily_sales | Indicadores diarios de ventas |
| fct_channel_performance | Rendimiento de canales de adquisición |
| fct_product_performance | Rendimiento comercial de productos |

**Materialización:** Table.

[Consultar modelos Marts](models/marts/)

## 7. Modelo seleccionado – One Big Table (OBT)

Se seleccionó el modelo `obt_orders_enriched` como producto
analítico principal del proyecto.

La tabla integra información de:

- Pedidos.
- Sesiones de navegación.
- Productos principales.
- Artículos adquiridos.
- Ventas cruzadas.
- Reembolsos.
- Canales de adquisición.
- Ingresos netos.

La granularidad definida corresponde a una fila por pedido.

Antes de realizar las uniones, los artículos y reembolsos
se agrupan por order_id para evitar la multiplicación de filas
asociada a estas relaciones.

### 7.1. Campos calculados

| Campo | Descripción |
|---|---|
| margin_usd | Margen del pedido |
| item_count | Cantidad de artículos |
| cross_sell_count | Cantidad de artículos adicionales |
| refund_amount | Importe reembolsado |
| net_revenue | Ingreso después de reembolsos |
| order_tier | Clasificación según el valor del pedido |
| channel_group | Agrupación del canal de adquisición |

### 7.2. Justificación del modelo OBT

La elección de One Big Table responde a la necesidad de
simplificar las consultas analíticas y facilitar la construcción
de informes y dashboards.

Entre sus ventajas se encuentran la reducción de uniones en
las consultas finales y la disponibilidad de indicadores
comerciales en una misma tabla.

Como contrapartida, este diseño introduce redundancia de datos
y requiere controlar la granularidad durante las transformaciones.

[Consultar código del modelo OBT](models/marts/obt_orders_enriched.sql)

## 8. Ejecución del proyecto

Se utilizó el perfil `maven_fuzzy_factory`, configurado localmente
para conectarse a MotherDuck mediante el adaptador DuckDB.

Los esquemas de destino utilizados fueron:

| Capa | Esquema |
|---|---|
| Staging | clase5_miguel_staging |
| Intermediate | clase5_miguel |
| Marts | clase5_miguel_marts |

La autenticación se gestiona mediante la variable de entorno
`MOTHERDUCK_TOKEN`.

### 8.1. Comandos de ejecución

Con el perfil local configurado en el directorio del proyecto:

```bash
dbt deps
dbt parse --profiles-dir . --target dev
dbt run --select +obt_orders_enriched --profiles-dir . --target dev
```

### 8.2. Resultados de la ejecución

La ejecución del modelo OBT y sus dependencias finalizó
correctamente.

| Indicador | Resultado |
|---|---:|
| Modelos ejecutados | 6 |
| Vistas creadas | 5 |
| Tablas creadas | 1 |
| Modelos exitosos | 6 |
| Errores | 0 |
| Tiempo de ejecución | 37,69 segundos |

El proyecto contiene diez modelos. La ejecución documentada
corresponde a los seis modelos seleccionados para construir
el mart OBT.

## 9. Validación de calidad de datos

Se ejecutó la siguiente consulta en MotherDuck para validar
la granularidad del modelo OBT.

```sql
SELECT
    COUNT(*) AS total_filas,
    COUNT(order_id) AS filas_con_order_id,
    COUNT(DISTINCT order_id) AS pedidos_distintos
FROM airbyte_curso.clase5_miguel_marts.obt_orders_enriched;
```

### Resultado obtenido

| Indicador | Resultado |
|---|---:|
| Total de filas | 32.313 |
| Filas con identificador | 32.313 |
| Pedidos distintos | 32.313 |
| Identificadores duplicados | 0 |
| Identificadores nulos | 0 |

Los resultados confirman que el modelo contiene una fila
por pedido en los datos analizados.

El proyecto también cuenta con pruebas de datos definidas
en archivos YAML y SQL. Su ejecución mediante dbt test
queda pendiente de validación.

## 10. Consulta analítica – Ventas por canal

Se realizó un análisis de los ingresos generados por cada
canal de adquisición utilizando el modelo OBT.

```sql
SELECT
    channel_group AS canal,
    COUNT(*) AS cantidad_pedidos,
    ROUND(SUM(price_usd), 2) AS ventas_brutas_usd,
    ROUND(SUM(net_revenue), 2) AS ingresos_netos_usd
FROM airbyte_curso.clase5_miguel_marts.obt_orders_enriched
GROUP BY channel_group
ORDER BY ingresos_netos_usd DESC;
```

### Resultados obtenidos en MotherDuck

| Canal | Pedidos | Ventas brutas USD | Ingresos netos USD |
|---|---:|---:|---:|
| Google Search | 21.333 | 1.276.144,89 | 1.219.090,43 |
| Direct | 6.118 | 371.433,03 | 355.740,23 |
| Bing Search | 4.519 | 268.672,50 | 257.112,85 |
| Social Media | 343 | 22.259,33 | 21.227,55 |
| **Total** | **32.313** | **1.938.509,75** | **1.853.171,06** |

### Interpretación

Google Search constituye el principal canal de adquisición,
con aproximadamente el 65,78 % de los ingresos netos registrados.

El modelo permite identificar la participación de cada canal
en las ventas y analizar el efecto económico de los reembolsos.

La diferencia entre las ventas brutas y los ingresos netos
asciende a USD 85.338,69 en el conjunto de datos analizado.

## 11. Documentación y gráfico de linaje (DAG)

La documentación del proyecto fue generada mediante dbt Docs.

```bash
dbt docs generate --profiles-dir . --target dev
dbt docs serve --port 8081 --profiles-dir . --target dev
```

El siguiente gráfico representa las dependencias entre las
tablas de origen, los modelos de transformación y los modelos
analíticos finales.

![DAG del proyecto Maven Fuzzy Factory](github_cap.png)

*Figura 1. Gráfico de linaje generado mediante dbt Docs.*

El DAG permite visualizar la trazabilidad de los datos desde
las seis tablas de origen hasta los modelos de consumo analítico.

Se observa la integración de stg_orders y stg_sessions mediante
int_orders_sessions, que posteriormente alimenta al modelo
obt_orders_enriched.

## 12. Estructura del repositorio

```text
clase5-maven-fuzzy-factory/
│
├── models/
│   ├── staging/
│   │   ├── _sources.yml
│   │   ├── _stg__models.yml
│   │   ├── stg_sessions.sql
│   │   ├── stg_orders.sql
│   │   ├── stg_order_items.sql
│   │   ├── stg_pageviews.sql
│   │   └── stg_refunds.sql
│   │
│   ├── intermediate/
│   │   ├── _intermediate__models.yml
│   │   └── int_orders_sessions.sql
│   │
│   └── marts/
│       ├── _marts__models.yml
│       ├── obt_orders_enriched.sql
│       ├── fct_daily_sales.sql
│       ├── fct_channel_performance.sql
│       └── fct_product_performance.sql
│
├── tests/
│   └── assert_positive_revenue.sql
│
├── dbt_project.yml
├── packages.yml
├── package-lock.yml
├── github_cap.png
├── .gitignore
└── README_CLASE5.md
```

## 13. Conclusiones

La implementación permitió transformar los datos comerciales
de Maven Fuzzy Factory mediante una arquitectura de tres capas
en dbt.

El modelo One Big Table consolidó 32.313 pedidos y permitió
analizar los ingresos netos por canal de adquisición mediante
consultas SQL simples.

La documentación automática, el gráfico de linaje y el control
de versiones mediante GitHub facilitan la trazabilidad,
el mantenimiento y la revisión del proyecto.

---

**Autor:** Miguel Ángel Vera  
**Actividad:** Tarea Clase 5 – Proyecto dbt  
**Herramientas:** Airbyte, MotherDuck, DuckDB, dbt y GitHub

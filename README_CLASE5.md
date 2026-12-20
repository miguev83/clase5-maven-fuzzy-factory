# Clase 5 - Maven Fuzzy Factory (copia de trabajo)

Esta carpeta es una copia de trabajo del proyecto dbt existente. No modifica el proyecto original ni incluye el archivo de credenciales original. Los modelos originales de staging, marts y sus dependencias fueron copiados para revisión.

## Estado

- Fuente declarada: `raw` en `airbyte_curso.main`, con seis tablas de Maven Fuzzy Factory. Son seis tablas de una conexión MySQL; no se ha verificado que representen dos sistemas de origen diferentes.
- Staging: cinco modelos existentes: sesiones, órdenes, artículos, páginas y reembolsos.
- Intermediate: `int_orders_sessions` relaciona órdenes con sesiones mediante LEFT JOIN.
- Mart OBT: `obt_orders_enriched` usa el modelo intermedio, además de productos, artículos y reembolsos.
- La comprobación `dbt parse` terminó correctamente, con una advertencia de deprecación de la sintaxis de `accepted_values` preexistente. Los diez modelos y sus columnas tienen descripciones en los archivos YAML.
- Se ejecutó `dbt run --select +obt_orders_enriched`: seis modelos finalizaron correctamente. Se generó el catálogo dbt Docs. La ejecución fue `run`, no ejecutó las pruebas; los demás modelos no seleccionados requieren ejecución y validación propias.

## Precauciones antes de ejecutar

El perfil de trabajo usa un token proporcionado en la variable `MOTHERDUCK_TOKEN` y no lo incluye en el archivo. No ejecutar `dbt debug` para capturas, porque el adaptador mostró el token en una ejecución anterior. Revocar el token expuesto y usar otro vigente.

El destino previsto es `airbyte_curso`, con esquemas `clase5_miguel`, `clase5_miguel_staging` y `clase5_miguel_marts`. Comprobar previamente en MotherDuck que no contienen objetos ajenos o existentes que no deban sobrescribirse. dbt puede crear o reemplazar vistas y tablas de esos destinos. La fuente `airbyte_curso.main` se consulta y no debe reemplazarse.

`int_orders_sessions` presupone que `website_session_id` es único en `stg_sessions`; si hay duplicados, la unión puede multiplicar órdenes. Antes de afirmar que el mart conserva una fila por orden hay que comprobar esta condición y validar los resultados.

## Evidencias a obtener

1. Estructura del proyecto y `dbt_project.yml` sin datos sensibles.
2. `_sources.yml` y al menos dos modelos staging de tablas distintas.
3. Modelo intermediate y sus dependencias `ref()`.
4. Modelo OBT conectado al intermediate.
5. Ejecución real de dbt, sin mostrar tokens ni datos sensibles.
6. DAG de `dbt docs` y estado Git del proyecto que se decida entregar.

Se intentó inicializar Git localmente en la copia; una comprobación posterior no pudo reconocer el repositorio, por lo que su estado debe revisarse antes de versionar. No se ha subido a GitHub ni GitLab. El repositorio original mantiene cambios locales de Prefect que deben revisarse por separado.

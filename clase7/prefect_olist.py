import importlib.util
import os
from pathlib import Path
from dotenv import load_dotenv
BASE = Path(__file__).resolve().parent
load_dotenv(BASE / ".env", override=False)
from prefect import flow, get_run_logger
spec = importlib.util.spec_from_file_location("airbyte_local", BASE / "ecommerce_pipeline_corregido.py")
mod = importlib.util.module_from_spec(spec)
spec.loader.exec_module(mod)
mod.CONNECTION_ID = os.getenv("OLIST_AIRBYTE_CONNECTION_ID", "fce01634-34fa-4171-a372-14d893fa0d8a")
mod.PROJECT = BASE / "dbt_olist"

@flow(name="Clase 7 - Olist Airbyte dbt")
def olist_pipeline():
    logger = get_run_logger()
    if not os.getenv("MOTHERDUCK_TOKEN"):
        raise RuntimeError("Falta MOTHERDUCK_TOKEN en la ventana de PowerShell.")
    if not (mod.PROJECT / "dbt_project.yml").exists() or not mod.DBT.exists():
        raise RuntimeError("No se encontro el proyecto dbt o el ejecutable.")
    logger.info("Iniciando sincronizacion de Olist.")
    job = mod.extract_and_load()
    logger.info("Airbyte finalizo correctamente. Iniciando dbt build.")
    mod.transform_and_test(True, True)
    logger.info("Flujo Olist completado. Trabajo Airbyte: %s", job)

if __name__ == "__main__":
    olist_pipeline()

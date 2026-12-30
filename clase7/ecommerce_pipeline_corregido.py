"""Flujo Prefect para Airbyte local y dbt. Por defecto solo verifica Airbyte."""
import argparse
import base64
import json
import os
import subprocess
import time
from pathlib import Path

import httpx
from dotenv import load_dotenv
from prefect import flow, task, get_run_logger

load_dotenv()
API = os.getenv("AIRBYTE_API_URL", "http://127.0.0.1:8001/api/public/v1").rstrip("/")
CONNECTION_ID = os.getenv("AIRBYTE_CONNECTION_ID", "3ad413e2-6737-4f9d-8962-2f9120930bc8")
ROOT = Path.home() / "Proyectos" / "dbt"
PROJECT = Path(__file__).resolve().parent.parent / "dbt"
DBT = ROOT / "dbt-env" / "Scripts" / "dbt.exe"
KUBECONFIG = "/home/mvera/.airbyte/abctl/abctl.kubeconfig"
MAX_WAIT = int(os.getenv("AIRBYTE_SYNC_TIMEOUT_SECONDS", "7200"))


def credentials():
    client_id = os.getenv("AIRBYTE_CLIENT_ID")
    client_secret = os.getenv("AIRBYTE_CLIENT_SECRET")
    if bool(client_id) != bool(client_secret):
        raise RuntimeError("Configure ambos AIRBYTE_CLIENT_ID y AIRBYTE_CLIENT_SECRET, o ninguno.")
    if client_id:
        return client_id, client_secret
    command = ["wsl.exe", "-d", "Ubuntu", "-u", "mvera", "--", "kubectl",
               "--kubeconfig", KUBECONFIG, "-n", "airbyte-abctl", "get",
               "secret", "airbyte-auth-secrets", "-o", "json"]
    try:
        result = subprocess.run(command, capture_output=True, text=True, check=True, timeout=30)
        fields = json.loads(result.stdout)["data"]
        return tuple(base64.b64decode(fields[key]).decode("utf-8") for key in
                     ("instance-admin-client-id", "instance-admin-client-secret"))
    except (subprocess.SubprocessError, OSError, KeyError, ValueError):
        raise RuntimeError("No se pudieron obtener credenciales locales de Airbyte desde WSL.") from None


def request(method, path, payload=None):
    client_id, client_secret = credentials()
    try:
        with httpx.Client(timeout=30, trust_env=False) as client:
            auth = client.post(API + "/applications/token", json={
                "client_id": client_id, "client_secret": client_secret,
                "grant-type": "client_credentials"})
            if not auth.is_success:
                raise RuntimeError("Autenticacion de Airbyte fallo (HTTP %s)." % auth.status_code)
            token = auth.json()["access_token"]
            response = client.request(method, API + path,
                                      headers={"Authorization": "Bearer " + token}, json=payload)
            if not response.is_success:
                raise RuntimeError("Airbyte rechazo la solicitud (HTTP %s)." % response.status_code)
            return response.json()
    except (httpx.HTTPError, KeyError, ValueError):
        raise RuntimeError("No se pudo comunicar con la API de Airbyte; compruebe WSL y el puerto 8001.") from None


def check_connection():
    data = request("GET", "/connections/" + CONNECTION_ID)
    if data.get("connectionId") != CONNECTION_ID:
        raise RuntimeError("Airbyte devolvio una conexion diferente o una respuesta inesperada.")
    print("Conexion Airbyte verificada correctamente: " + CONNECTION_ID)


@task(name="Extract and Load with Airbyte", retries=0)
def extract_and_load():
    logger = get_run_logger()
    check_connection()
    # Do not retry creation: a network failure may conceal a successfully created job.
    job = request("POST", "/jobs", {"jobType": "sync", "connectionId": CONNECTION_ID})
    job_id = job.get("jobId")
    if job_id is None:
        raise RuntimeError("Airbyte no devolvio un jobId; revise Airbyte antes de reintentar.")
    logger.info("Trabajo de Airbyte iniciado: %s", job_id)
    deadline = time.monotonic() + MAX_WAIT
    while time.monotonic() < deadline:
        status = request("GET", "/jobs/" + str(job_id)).get("status")
        logger.info("Estado del trabajo %s: %s", job_id, status)
        if status == "succeeded":
            return job_id
        if status in ("failed", "cancelled", "canceled", "incomplete"):
            raise RuntimeError("El trabajo Airbyte %s finalizo con estado %s." % (job_id, status))
        time.sleep(10)
    raise TimeoutError("Se agoto la espera del trabajo %s; revise Airbyte antes de reintentar." % job_id)


def run_dbt(action, select=None):
    if not DBT.is_file() or not (PROJECT / "dbt_project.yml").is_file():
        raise RuntimeError("No se encontro el ejecutable dbt o el proyecto indicado.")
    if not os.getenv("MOTHERDUCK_TOKEN"):
        raise RuntimeError("Falta MOTHERDUCK_TOKEN en el proceso que ejecuta Prefect.")
    args = [str(DBT), action, "--profiles-dir", str(PROJECT), "--target", "dev"]
    if select:
        args.extend(["--select", select])
    result = subprocess.run(args, cwd=str(PROJECT), check=False)
    if result.returncode:
        raise RuntimeError("dbt %s termino con codigo %s." % (action, result.returncode))


@task(name="Transform and test with dbt")
def transform_and_test(run_transform=True, run_tests=True, select=None):
    if run_transform and run_tests:
        run_dbt("build", select)
    elif run_transform:
        run_dbt("run", select)
    elif run_tests:
        run_dbt("test", select)


@flow(name="Ecommerce ELT Pipeline", log_prints=True)
def ecommerce_pipeline(run_extract=True, run_transform=True, run_tests=True,
                       run_docs=False, dbt_select=None):
    job_id = extract_and_load() if run_extract else None
    if run_transform or run_tests:
        transform_and_test(run_transform, run_tests, dbt_select)
    if run_docs:
        # docs generate is intentionally expressed explicitly rather than a model selector.
        if not os.getenv("MOTHERDUCK_TOKEN"):
            raise RuntimeError("Falta MOTHERDUCK_TOKEN para generar la documentacion.")
        result = subprocess.run([str(DBT), "docs", "generate", "--profiles-dir", str(PROJECT),
                                 "--target", "dev"], cwd=str(PROJECT), check=False)
        if result.returncode:
            raise RuntimeError("dbt docs generate fallo.")
    return {"airbyte_job_id": job_id, "status": "success"}


@flow(name="dbt Only Pipeline", log_prints=True)
def dbt_only_pipeline(select=None, run_tests=True):
    transform_and_test(True, run_tests, select)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description="Verifica Airbyte o ejecuta el flujo cuando se solicita.")
    group = parser.add_mutually_exclusive_group()
    group.add_argument("--run", action="store_true", help="Ejecutar el flujo completo una vez.")
    group.add_argument("--serve", action="store_true", help="Servir el deployment existente y su horario.")
    args = parser.parse_args()
    if args.run:
        ecommerce_pipeline()
    elif args.serve:
        ecommerce_pipeline.serve(name="ecommerce-daily")
    else:
        check_connection()

# Remote Spark Job Submission with Apache Airflow (`SSHOperator`)

A self-contained demo showing how to submit **PySpark** applications from **Apache Airflow** (via Astronomer Astro CLI) to a remote **Apache Spark** cluster using `SSHOperator`.

## Architecture

This environment spins up **7 Docker containers** on a shared Docker network:

- **Airflow (Astro Runtime):** Scheduler, Webserver, Postgres Metastore, Triggerer
- **Spark Cluster:** 1 Spark Master (with SSH enabled via `Dockerfile-spark`) + 2 Spark Workers

<p align="center">
  <img src="docs/images/architecture-overview.png" alt="Airflow and remote Spark cluster architecture" />
</p>

## Getting Started

### Option 1: GitHub Codespaces (Zero Local Setup)

1. Fork this repository.
2. Create a new GitHub Codespace on your fork (select at least **4 cores**).
3. Wait a few minutes while `.devcontainer/setup.sh` copies `.env.example` to `.env`, runs `astro dev start`, builds `Dockerfile-spark`, and brings up the Spark cluster.
4. Open the **Ports** tab and launch port **`8080`** for the Airflow UI.

### Option 2: Gitpod

1. Install the Gitpod browser extension ([Chrome](https://chrome.google.com/webstore/detail/gitpod-online-ide/dodmmooeoklaejobgleioelladacbeki) or [Firefox](https://addons.mozilla.org/firefox/addon/gitpod/)).
2. Click the Gitpod button on the repository page to launch the workspace.
3. Wait for initialization to finish, then open forwarded port **`8080`** for the Airflow UI.

<p align="center">
  <img src="docs/images/ports.png" alt="Forwarded ports for Airflow and Spark UI" />
</p>

### Option 3: Local Docker + Astro CLI

```bash
git clone https://github.com/AHMEDBEL529/remote-spark-job-with-airflow-demo.git
cd remote-spark-job-with-airflow-demo

cp .env.example .env
astro dev start

# Build the SSH-enabled Spark master image and attach the Spark cluster to Airflow's Docker network
docker build -t custom-spark -f Dockerfile-spark .
AIRFLOW_NETWORK=$(docker network ls --filter "name=.*airflow" --format "{{.Name}}" | head -n 1)
sed -i.bak "s/AIRFLOW_NETWORK/${AIRFLOW_NETWORK}/g" docker-compose-spark.yml
docker compose -f docker-compose-spark.yml up -d
```

## Running the Demo Pipeline

1. Open the Airflow UI (`http://localhost:8080` or forwarded port `8080`) and unpause the `remote_spark_job_example` DAG.

<p align="center">
  <img src="docs/images/dag-unpause.png" alt="Unpause remote_spark_job_example DAG" />
</p>

2. Open the Spark Master UI on port **`8081`** to monitor the running PySpark job (`pi.py`).
3. Inspect the execution output in Airflow by opening the logs of the `run_job` task.

<p align="center">
  <img src="docs/images/task-logs.png" alt="Airflow run_job task logs" />
</p>

## Project Structure

```text
.
├── .astro/                    # Astro CLI project configuration & DAG integrity check
├── .devcontainer/             # GitHub Codespaces container & bootstrap script
├── .gitpod.yml                # Gitpod workspace configuration
├── dags/
│   ├── remote_spark_job_example.py  # Main DAG submitting PySpark jobs via SSHOperator
│   ├── example_dag_basic.py         # Sample TaskFlow ETL DAG
│   └── example_dag_advanced.py      # Sample branching/TaskGroup DAG
├── tests/                     # Pytest DAG validation suite
├── Dockerfile                 # Astro Runtime Airflow image
├── Dockerfile-spark           # Bitnami Spark 3.5 master image with OpenSSH server
├── docker-compose-spark.yml   # 1 Spark master + 2 Spark workers Compose setup
├── .env.example               # Example AIRFLOW_CONN_SPARK_DEFAULT SSH connection
├── requirements.txt           # Python provider packages (apache-airflow-providers-ssh)
└── docs/images/               # Architecture diagram & UI screenshots
```

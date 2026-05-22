# Modern Data Warehouse & Analytics Project

This project simulates a real data engineering pipeline — data comes in from three different sources, gets processed through a layered warehouse, and ends up ready for analysis. The whole thing runs locally inside Docker so you can spin it up without installing anything manually.

The stack includes Kafka/spark streaming for streaming, Spark for processing, HDFS as a data lake, PostgreSQL as the warehouse, and Airflow to orchestrate the daily pipeline. I followed the Medallion Architecture (Bronze → Silver → Gold) to keep each layer's responsibility clear.

---

## Architecture

![Data Architecture](./images/Data%20Architecture.jpg)

The data flows like this:

- **Sources** — Kafka (streaming sales), a CRM API (JSON), and ERP flat files (CSV)
- **Ingestion** — Spark reads all three sources and writes raw data into HDFS
- **Warehouse** — Airflow runs a daily DAG to load/Writes data to/from hadoop, Then transforms data across three PostgreSQL schemas: Bronze (raw), Silver (cleaned), Gold (aggregated)
- **Analytics** — SQL queries on the Gold layer for customer, product, and sales insights

---

## Tech Stack

| Tool | Version |
|------|---------|
| Apache Kafka (Confluent) | 7.6.1 |
| Apache Spark | 3.5.0 |
| Apache Hadoop (HDFS) | 3.2.1 |
| Apache Airflow | 2.7.1 |
| PostgreSQL (warehouse) | 15 |
| pgAdmin | 4 |
| Jupyter Notebook | PySpark 3.5.0 |
| Docker & Docker Compose | v2 |

---

## Project Structure

```
Big Data Project/
├── bigdata.yaml                            # Docker Compose — all services
├── .env.example                            # Environment variable template
├── dags/
│   ├── dag1.py                             # Airflow DAG (Bronze → Silver → Gold)
│   └── sql/
│       ├── bronze_layer.sql
│       ├── silver_layer.sql
│       └── gold_layer.sql
├── datasets/
│   ├── Stream Data (Kafka)/                # Sales records (streaming)
│   ├── ERP System (Spark)/                 # Customer & product CSVs
│   └── CRM System API/                     # Customer & product JSONs
├── scripts/
│   ├── producer_sales.ipynb                # Publishes sales data to Kafka
│   ├── load data into hadoop.ipynb         # Spark → HDFS
│   └── load data from hdfs to postgres.ipynb #load data from hdfs and connects to postgres
├── shared/                                 # Shared volume between containers
├── jars/                                   # PostgreSQL JDBC driver
└── images/
```

---

## Prerequisites

- Docker Desktop v24+ with at least **8 GB RAM** allocated (12 GB recommended)
- Docker Compose v2
- ~20 GB free disk space

---

## Setup

### 1. Clone the repo

```bash
git clone https://github.com/your-username/big-data-project.git
cd big-data-project
```

### 2. Set up your environment file

```bash
cp .env.example .env
```

Open `.env` and fill in:
- Your Kaggle API credentials (from kaggle.com/account → Create New Token)
- A Fernet key for Airflow (generate one with the command in the file)
- Any passwords you want to change

### 3. Start everything

```bash
docker compose -f bigdata.yaml up -d
```

Give it about 2 minutes for all services to finish initializing, then check they're all running:

```bash
docker compose -f bigdata.yaml ps
```

---

## Service URLs

| Service | URL | Login |
|---------|-----|-------|
| Airflow | http://localhost:8089 | admin / *(your .env password)* |
| Spark Master UI | http://localhost:8080 | — |
| Jupyter | http://localhost:8888 | no password |
| Kafka UI | http://localhost:8090 | — |
| Hadoop NameNode | http://localhost:9870 | — |
| pgAdmin | http://localhost:8085 | *(your .env credentials)* |
| PostgreSQL | localhost:5432 | *(your .env credentials)* |

---

## Running the Pipeline

The pipeline has four steps and needs to be run in order the first time.

**Step 1 — Produce streaming data**

Open Jupyter at http://localhost:8888 and run `producer_sales.ipynb`. This sends sales records into the Kafka topic.

**Step 2 — Load raw data into HDFS**

Run `load data into hadoop.ipynb`. Spark reads from Kafka and the ERP/CRM datasets and stores everything in HDFS — this is the raw Bronze layer in the data lake.

**Step 3 — Move data from HDFS into PostgreSQL**

Run `load data from hdfs to postgres.ipynb`. Spark reads from HDFS and loads the data into the `bronze` schema in PostgreSQL.

**Step 4 — Run the Airflow DAG**

Go to Airflow at http://localhost:8089, enable the `bigdataproject` DAG, and trigger a run. It runs three tasks in sequence:

```
bronze_task → silver_task → gold_task
```

After this completes, your Gold schema is ready to query.

---

## Data Model

The warehouse uses a star schema in the Gold layer with a sales fact table and three dimensions: customers, products, and location.

Each layer in PostgreSQL has a clear role:

| Schema | What's in it |
|--------|-------------|
| `bronze` | Raw data loaded as-is — all columns are varchar |
| `silver` | Cleaned data — proper types, duplicates removed, values standardized |
| `gold` | Aggregated and joined — this is what you query for analysis |

---

## Analytics

The Gold layer is designed to answer three types of questions:

- **Customer behavior** — segmentation, purchase frequency, patterns by demographics
- **Product performance** — which products sell, revenue per product line
- **Sales trends** — growth over time, seasonal patterns

---

## Stopping the Project

```bash
docker compose -f bigdata.yaml down
```

If you want to wipe all data and start clean:

```bash
docker compose -f bigdata.yaml down -v
```



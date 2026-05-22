from airflow import DAG
from airflow.providers.postgres.operators.postgres import PostgresOperator
from datetime import datetime

with DAG(
    dag_id='bigdataproject',
    start_date=datetime(2025, 6, 1),
    schedule_interval='@daily',
    catchup=False
) as dag:

   
   bronze_task = PostgresOperator(   
        task_id='bronze_task',
        postgres_conn_id='my_postgres_connection',
        sql='sql/bronze_layer.sql'
    )

    silver_task = PostgresOperator(   
        task_id='silver_task',
        postgres_conn_id='my_postgres_connection',
        sql='sql/silver_layer.sql'
    )

    gold_task = PostgresOperator(   
        task_id='gold_task',
        postgres_conn_id='my_postgres_connection',
        sql='sql/gold_layer.sql'
    )

bronze_task >> silver_task >> gold_task    
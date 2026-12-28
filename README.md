## Estrutura do repositório

| Pasta                   | Conteúdo                                                                                                                       |
| ----------------------- | ------------------------------------------------------------------------------------------------------------------------------- |
| `nyc_taxi_lakehouse/` | Projeto dbt (transformações Silver e Gold). Convenções e como rodar no [README do projeto dbt](nyc_taxi_lakehouse/README.md) |
| `setup/`              | Scripts SQL idempotentes que criam schemas e volumes no Databricks                                                              |
| `ingestion/` | Notebooks de carga da landing para a bronze |

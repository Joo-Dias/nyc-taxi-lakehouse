-- Cria a estrutura da landing zone e da camada bronze no catálogo nyc_taxi

USE CATALOG nyc_taxi;

CREATE SCHEMA IF NOT EXISTS landing
    COMMENT 'Arquivos brutos recebidos das fontes, sem nenhuma transformação';

CREATE SCHEMA IF NOT EXISTS bronze
    COMMENT 'Tabelas Deltas com os dados brutos das fontes';

CREATE VOLUME IF NOT EXISTS landing.raw_files
  COMMENT 'Arquivos Parquet e CSV do NYC TLC, organizados por fonte e período';
## nyc_taxi_lakehouse — projeto dbt

Projeto dbt do pipeline [nyc-taxi-lakehouse](../README.md). Transforma as corridas de táxi da NYC TLC, carregadas na camada Bronze, em modelos limpos (Silver) e analíticos (Gold) no Databricks.

## Como rodar

Pré-requisitos: ambiente criado com `uv sync`, `.env` preenchido (veja
`../.env.example`) e `profiles.example.yml` copiado para `~/.dbt/profiles.yml`.

```powershell
cd nyc_taxi_lakehouse
uv run --env-file ../.env dbt debug   # valida configuração e conexão
uv run --env-file ../.env dbt build   # roda modelos e testes
```

## Camadas

O projeto segue a arquitetura medalhão, mapeada para as camadas recomendadas
pela dbt Labs (staging → intermediate → marts).

| Medalhão | Pasta                       | Prefixo             | Materialização            | Responsabilidade                                                    |
| --------- | --------------------------- | ------------------- | --------------------------- | ------------------------------------------------------------------- |
| Bronze    | — (`sources`)            | —                  | — (carregada via notebook) | Dado bruto, como chegou da fonte. O dbt apenas lê                  |
| Silver    | `models/staging/<fonte>/` | `stg_`            | view                        | Um modelo por tabela de origem: renomeia, tipa, limpa e deduplica   |
| Silver    | `models/intermediate/`    | `int_`            | ephemeral                   | Lógica reutilizável que combina e prepara modelos antes dos marts |
| Gold      | `models/marts/`           | `fct_` / `dim_` | table                       | Modelos dimensionais prontos para consumo pelo dashboard            |

A materialização é definida por pasta no `dbt_project.yml`: todo modelo novo
herda a regra da sua camada.

## Convenções de nomenclatura

**Modelos**

- `stg_<fonte>__<entidade>`: o duplo underscore separa a fonte da entidade sem
  ambiguidade, mesmo quando as duas têm underscore no nome. Em
  `stg_tlc__yellow_trips`, a fonte é `tlc` e a entidade é `yellow_trips`.
- `int_<entidade>_<transformação>`: ex.: `int_trips_enriched`.
- `fct_<processo>`: eventos e medidas de um processo de negócio, uma linha por
  evento. Ex.: `fct_trips` (uma linha por corrida).
- `dim_<entidade>`: contexto descritivo usado para filtrar e agrupar os fatos.
  Ex.: `dim_zones`.

**Colunas**

- `snake_case`, em inglês.
- Chaves: `<entidade>_id` (ex.: `zone_id`).
- Datas e horários: sufixo `_at` (ex.: `pickup_at`).
- Booleanos: prefixo `is_` ou `has_` (ex.: `is_airport_trip`).

## Regras por camada

- **Staging** lê de `source()` e `seeds()`, em relação 1:1 com a tabela de origem.
  Sem joins e sem agregações.
- **Intermediate e marts** leem apenas de outros modelos, via `ref()`. Nunca
  escreva o nome de uma tabela diretamente no SQL.
- **Marts** nunca leem direto de uma source.
- **Consumidores** (dashboard, análises) leem apenas os marts.

## Decisões

- **Intermediate como `ephemeral`:** modelos intermediários são passos internos,
  sem consumidor direto. Como `ephemeral`, viram CTEs no SQL de quem os usa e
  não poluem o catálogo com objetos que ninguém consulta. Trade-off: não dá
  para consultá-los diretamente. Quando um deles precisar ser depurado ou
  testado, a materialização daquele modelo específico pode ser trocada para
  `view` na config do próprio modelo.
- **Warning esperado no `dbt parse`:** enquanto as pastas de camada não tiverem
  modelos, o dbt avisa que as configurações delas não se aplicam a nenhum
  recurso. O aviso some quando os primeiros modelos forem criados (Fase 2).

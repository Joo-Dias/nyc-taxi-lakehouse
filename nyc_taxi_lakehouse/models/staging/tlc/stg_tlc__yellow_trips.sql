WITH source AS ( -- Pegando dados da origem
        SELECT * FROM {{ source('tlc', 'yellow_trips') }}
),

renamed AS ( -- Padronizando os dados da origem
    SELECT
    -- Identificadores
    CAST(VendorID AS INT) AS vendor_id,
    CAST(RatecodeID AS INT) AS rate_code_id,
    CAST(PULocationID AS INT) AS pickup_zone_id,
    CAST(DOLocationID AS INT) AS dropoff_zone_id,
    CAST(payment_type AS INT) AS payment_type_id,

    -- Datas
    CAST(tpep_pickup_datetime AS TIMESTAMP) AS pickup_at,
    CAST(tpep_dropoff_datetime AS TIMESTAMP) AS dropoff_at,

    -- Detalhes da corridas
    CAST(passenger_count AS INT) AS passenger_count,
    CAST(trip_distance AS DOUBLE) AS trip_distance_miles,
    CASE UPPER(store_and_fwd_flag)
        WHEN 'Y' THEN TRUE
        WHEN 'N' THEN FALSE
    END AS is_store_and_forward,

    -- Valores em dólar
    CAST(fare_amount AS DECIMAL(10,2)) AS fare_amount,
    CAST(extra AS DECIMAL(10,2)) AS extra_amount,
    CAST(mta_tax AS DECIMAL(10,2)) AS mta_tax_amount,
    CAST(tip_amount AS DECIMAL(10,2)) AS tip_amount,
    CAST(tolls_amount AS DECIMAL(10,2)) AS tolls_amount,
    CAST(improvement_surcharge AS DECIMAL(10,2)) AS improvement_surcharge_amount,
    CAST(congestion_surcharge AS DECIMAL(10,2)) AS congestion_surcharge_amount,
    CAST(Airport_fee AS DECIMAL(10,2)) AS airport_fee_amount,
    CAST(cbd_congestion_fee AS DECIMAL(10,2)) AS cbd_congestion_fee_amount,
    CAST(total_amount AS DECIMAL(10, 2)) AS total_amount,

    -- Metadados
    _source_file,
    _source_year,
    _source_month,
    _ingested_at
FROM source
)

SELECT * FROM renamed
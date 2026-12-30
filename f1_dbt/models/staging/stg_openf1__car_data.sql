WITH source AS (
    SELECT 
        CAST(date AS TIMESTAMP) AS sample_time
        ,session_key
        ,driver_number
        ,speed AS speed_kmh
        ,CAST(n_gear AS INTEGER) AS gear
        ,CAST(rpm AS INTEGER) AS engine_rpm
        ,CAST(throttle AS FLOAT) AS throttle
        ,CAST(brake AS FLOAT) AS brake
        ,CAST(drs AS BOOLEAN) AS drs
    FROM {{ source('openf1', 'car_data') }}
)

SELECT * FROM source
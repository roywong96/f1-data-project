{{ config(materialized='table') }}

WITH race_window AS (
    SELECT
        session_key
        ,driver_number
        ,MIN(lap_start_time) AS race_start_time
        ,MAX(lap_start_time + to_seconds(lap_duration_s)) AS race_end_time
    FROM {{ ref('stg_openf1__laps') }}
    GROUP BY 1,2
)

, driver_names AS (
    SELECT
        session_key
        ,driver_number
        ,full_name AS driver_name
    FROM {{ ref('stg_openf1__drivers') }}
)

, race_telemetry AS (
    SELECT
        t.sample_time
        ,t.session_key
        ,t.driver_number
        ,d.driver_name
        ,t.speed_kmh
        ,t.gear
        ,t.engine_rpm
        ,t.throttle
        ,t.brake
        ,t.drs
    FROM {{ ref('stg_openf1__car_data') }} t
    INNER JOIN race_window w
        ON t.session_key = w.session_key
        AND t.driver_number = w.driver_number
    LEFT JOIN driver_names d
        ON t.session_key = d.session_key
        AND t.driver_number = d.driver_number
    WHERE 1=1
        AND t.sample_time >= w.race_start_time 
        AND t.sample_time <= w.race_end_time
        AND t.brake <> 104
)


SELECT
    session_key
    ,driver_number
    ,driver_name
    ,COUNT(*) AS sample_count
    ,MAX(speed_kmh) AS top_speed_kmh
    ,ROUND(AVG(speed_kmh), 1) AS avg_speed_kmh
    ,ROUND(100.0 * COUNT(*) FILTER (WHERE throttle = 100) / COUNT(*), 1) AS full_throttle_pct
    ,ROUND(100.0 * COUNT(*) FILTER (WHERE brake > 0) / COUNT(*), 1) AS braking_pct
FROM race_telemetry
GROUP BY 1, 2, 3


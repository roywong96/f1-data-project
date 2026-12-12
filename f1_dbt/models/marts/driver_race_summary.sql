{{ config(materialized='table') }}

WITH laps AS (
    SELECT 
        lap_start_time
        ,session_key
        ,driver_number
        ,lap_number
        ,sector_1_duration_s
        ,sector_2_duration_s
        ,sector_3_duration_s
        ,lap_duration_s
        ,is_pit_out_lap
    FROM {{ ref('stg_openf1__laps') }}
)

, drivers AS (
    SELECT 
        session_key
        ,driver_number
        ,full_name
        ,team_name
        ,team_colour
    FROM {{ ref('stg_openf1__drivers') }}
)

, merged AS (
    SELECT 
        l.lap_start_time
        ,l.session_key
        ,l.driver_number
        ,d.full_name AS driver_full_name
        ,d.team_name AS driver_team_name
        ,d.team_colour AS driver_team_colour
        ,l.lap_number
        ,l.sector_1_duration_s
        ,l.sector_2_duration_s
        ,l.sector_3_duration_s
        ,l.lap_duration_s
        ,l.is_pit_out_lap
    FROM laps l
    LEFT JOIN drivers d 
        ON l.session_key = d.session_key 
        AND l.driver_number = d.driver_number
)


SELECT
    session_key 
    ,driver_number
    ,driver_full_name
    ,driver_team_name
    ,COUNT(lap_number) AS lap_count
    ,MIN(lap_duration_s) AS fastest_lap_duration_s
    ,ARG_MIN(lap_number, lap_duration_s) AS fastest_lap_number
    ,ROUND(AVG(lap_duration_s), 3) AS avg_lap_duration_s
    ,COUNT(*) FILTER (WHERE is_pit_out_lap = TRUE) AS pit_stops_count
FROM merged
GROUP BY 1,2,3,4
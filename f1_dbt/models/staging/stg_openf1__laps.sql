WITH source AS (
  SELECT
    CAST(date_start AS TIMESTAMP) AS lap_start_time
    ,session_key
    ,driver_number
    ,lap_number
    ,duration_sector_1
    ,duration_sector_2
    ,duration_sector_3
    ,lap_duration
    ,is_pit_out_lap
  FROM {{ source('openf1', 'laps') }}
  WHERE 1=1
)

, renamed AS (
  SELECT
    lap_start_time
    ,session_key
    ,driver_number
    ,lap_number
    ,duration_sector_1 AS sector_1_duration_s
    ,duration_sector_2 AS sector_2_duration_s
    ,duration_sector_3 AS sector_3_duration_s
    ,lap_duration AS lap_duration_s
    ,is_pit_out_lap AS is_pit_out_lap
  FROM source
)

SELECT * FROM renamed
WITH source AS (
  SELECT
    session_key
    ,driver_number
    ,full_name
    ,team_name
    ,team_colour
  FROM {{ source('openf1', 'drivers') }}
  WHERE 1=1
)

SELECT * FROM source

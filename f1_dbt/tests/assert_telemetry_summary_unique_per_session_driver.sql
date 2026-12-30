SELECT
    session_key
    ,driver_number
    ,COUNT(*) AS row_count
FROM {{ ref('driver_telemetry_summary') }} WHERE 1=1
GROUP BY 1,2
HAVING COUNT(*) > 1
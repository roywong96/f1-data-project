SELECT 
    session_key
    ,driver_number
    ,lap_number
    ,COUNT(*) AS lap_count
FROM {{ref('stg_openf1__laps')}} WHERE 1=1
GROUP BY 1,2,3
HAVING COUNT(*) > 1
SELECT 
    session_key
    ,driver_number
    ,sample_time
    ,COUNT(*) AS row_count
FROM {{ref('stg_openf1__car_data')}} WHERE 1=1
GROUP BY 1,2,3
HAVING COUNT(*) > 1
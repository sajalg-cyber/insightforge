WITH typed AS (
    SELECT
        NULLIF(BTRIM(geolocation_zip_code_prefix), '') AS geolocation_zip_code_prefix,
        NULLIF(BTRIM(geolocation_lat), '')::NUMERIC(10, 7) AS latitude,
        NULLIF(BTRIM(geolocation_lng), '')::NUMERIC(10, 7) AS longitude,
        NULLIF(BTRIM(geolocation_city), '') AS geolocation_city,
        NULLIF(BTRIM(geolocation_state), '') AS geolocation_state
    FROM {{ source('olist_raw', 'olist_geolocation_dataset') }}
),
ranked AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY geolocation_zip_code_prefix
            ORDER BY
                geolocation_city,
                geolocation_state,
                latitude,
                longitude
        ) AS row_number
    FROM typed
)
SELECT
    geolocation_zip_code_prefix,
    latitude,
    longitude,
    geolocation_city,
    geolocation_state
FROM ranked
WHERE row_number = 1
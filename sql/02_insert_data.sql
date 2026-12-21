-- ============================================================================
-- 1. REAL CORINE 2018 DATA -> risk_zones (Ankara Bounding Box)
-- ============================================================================
INSERT INTO risk_zones (corine_code, land_cover_type, risk_score, area_ha, geom)
SELECT
    kod2018::VARCHAR(10),
    CASE LEFT(kod2018::TEXT, 3)
        WHEN '111' THEN 'Continuous urban fabric'
        WHEN '112' THEN 'Discontinuous urban fabric'
        WHEN '121' THEN 'Industrial or commercial units'
        WHEN '122' THEN 'Road and rail networks'
        WHEN '124' THEN 'Airports'
        WHEN '131' THEN 'Mineral extraction sites'
        WHEN '132' THEN 'Dump sites'
        WHEN '133' THEN 'Construction sites'
        WHEN '141' THEN 'Green urban areas'
        WHEN '142' THEN 'Sport and leisure facilities'
        WHEN '211' THEN 'Non-irrigated arable land'
        WHEN '212' THEN 'Permanently irrigated land'
        WHEN '213' THEN 'Rice fields'
        WHEN '221' THEN 'Vineyards'
        WHEN '222' THEN 'Fruit trees and berry plantations'
        WHEN '231' THEN 'Pastures'
        WHEN '242' THEN 'Complex cultivation patterns'
        WHEN '243' THEN 'Agriculture with natural vegetation'
        WHEN '311' THEN 'Broad-leaved forest'
        WHEN '312' THEN 'Coniferous forest'
        WHEN '313' THEN 'Mixed forest'
        WHEN '321' THEN 'Natural grasslands'
        WHEN '322' THEN 'Moors and heathland'
        WHEN '323' THEN 'Sclerophyllous vegetation'
        WHEN '324' THEN 'Transitional woodland-shrub'
        WHEN '331' THEN 'Beaches, dunes, sands'
        WHEN '332' THEN 'Bare rocks'
        WHEN '333' THEN 'Sparsely vegetated areas'
        WHEN '334' THEN 'Burnt areas'
        WHEN '411' THEN 'Inland marshes'
        WHEN '511' THEN 'Water courses'
        WHEN '512' THEN 'Water bodies'
        ELSE 'Other land cover'
    END AS land_cover_type,
    CASE
        WHEN LEFT(kod2018::TEXT, 3) IN ('311', '312', '313') THEN 5           -- Forest -> Very High
        WHEN LEFT(kod2018::TEXT, 3) IN ('323', '324') THEN 4                  -- Woodland-Shrub -> High
        WHEN LEFT(kod2018::TEXT, 3) IN ('321', '322', '243', '244') THEN 3    -- Grasslands / Agro-forestry -> Medium
        WHEN LEFT(kod2018::TEXT, 1) = '2' THEN 2                              -- Agricultural Areas -> Low
        ELSE 1                                                                -- Urban / Water / Bare -> Very Low
    END AS risk_score,
    ROUND(alan_ha::NUMERIC, 2),
    ST_Multi(ST_CollectionExtract(ST_MakeValid(geom), 3))::GEOMETRY(MultiPolygon, 4326)
FROM corine_raw
WHERE ST_Intersects(geom, ST_MakeEnvelope(30.8, 38.7, 34.1, 40.7, 4326))
  AND NOT ST_IsEmpty(ST_CollectionExtract(ST_MakeValid(geom), 3));

-- ============================================================================
-- 2. SYNTHETIC DATA -> airspace_zones (210 SHGM İHATTYS Polygons in Ankara)
-- ============================================================================
INSERT INTO airspace_zones (zone_name, ihattys_color, max_altitude_m, permission_req, geom)
SELECT
    'Ankara_Airspace_' || gs,
    (ARRAY['Green', 'Green', 'Orange', 'Red'])[1 + (gs % 4)],
    CASE (gs % 4)
        WHEN 3 THEN 0       -- Red zone
        WHEN 2 THEN 60      -- Orange zone
        ELSE 120            -- Green zone
    END,
    CASE WHEN (gs % 4) IN (2, 3) THEN TRUE ELSE FALSE END,
    ST_Buffer(
        ST_SetSRID(ST_MakePoint(31.5 + (random() * 2.1), 39.0 + (random() * 1.4)), 4326),
        0.03
    )::GEOMETRY(Polygon, 4326)
FROM generate_series(1, 210) AS gs;

-- ============================================================================
-- 3. SYNTHETIC DATA -> uav_stations (210 Multi-Center Standby Stations)
-- ============================================================================
INSERT INTO uav_stations (station_name, district, capacity, charging_pads, geom)
SELECT
    'UAV_Station_' || gs,
    (ARRAY['Kızılcahamam', 'Çamlıdere', 'Beypazarı', 'Nallıhan', 'Çubuk',
           'Kazan', 'Polatlı', 'Elmadağ', 'Gölbaşı', 'Çankaya',
           'Yenimahalle', 'Mamak', 'Altındağ', 'Kalecik', 'Haymana', 'Bala'])[1 + (gs % 16)],
    4 + (gs % 5),
    2 + (gs % 4),
    ST_SetSRID(ST_MakePoint(31.5 + (random() * 2.1), 39.0 + (random() * 1.4)), 4326)
FROM generate_series(1, 210) AS gs;

-- ============================================================================
-- 4. SYNTHETIC DATA -> uav_drones (250 UAVs with Okta et al. 2026 specs)
-- ============================================================================
INSERT INTO uav_drones (
    station_id, model_name, uav_class, comm_range_km,
    max_flight_time_min, cruising_speed_kmh, battery_pct, required_license, status
)
SELECT
    1 + (gs % 210),
    (ARRAY['PARS Long Endurance', 'Alpin VTOL', 'PARS Long Endurance', 'AirAks'])[1 + (gs % 4)],
    (ARRAY['Mid-range', 'Mid-range', 'Mid-range', 'Low-cost'])[1 + (gs % 4)],
    (ARRAY[60.0, 200.0, 60.0, 30.0])[1 + (gs % 4)],
    (ARRAY[240, 540, 240, 50])[1 + (gs % 4)],
    (ARRAY[50.0, 107.0, 50.0, 65.0])[1 + (gs % 4)],
    35 + (gs * 7 % 66),
    CASE WHEN (gs % 4) = 3 THEN 'P1' ELSE 'P2' END,
    (ARRAY['Standby', 'Standby', 'Standby', 'Dispatched', 'Charging', 'Maintenance'])[1 + (gs % 6)]
FROM generate_series(1, 250) AS gs;

-- ============================================================================
-- 5. SYNTHETIC DATA -> fire_alerts (250 Anonymized Alerts in Ankara)
-- ============================================================================
INSERT INTO fire_alerts (source_type, anon_source_code, alert_time, alert_status, geom)
SELECT
    (ARRAY['Watchtower', 'Satellite', 'Citizen'])[1 + (gs % 3)],
    CASE (gs % 3)
        WHEN 0 THEN 'TOWER_ANK_' || LPAD(gs::TEXT, 3, '0')
        WHEN 1 THEN 'SAT_FIRMS_' || LPAD(gs::TEXT, 3, '0')
        ELSE 'CITIZEN_ANON_' || LPAD(gs::TEXT, 3, '0')
    END,
    TIMESTAMP '2026-06-01 08:00:00' + (gs * INTERVAL '9 hours') + (random() * INTERVAL '4 hours'),
    (ARRAY['Confirmed', 'Confirmed', 'Confirmed', 'Confirmed', 'False Alarm'])[1 + (gs % 5)],
    ST_SetSRID(ST_MakePoint(31.5 + (random() * 2.1), 39.0 + (random() * 1.4)), 4326)
FROM generate_series(1, 250) AS gs;

-- Spatial Join: Match each alert to its CORINE Risk Zone and SHGM Airspace Zone
UPDATE fire_alerts fa
SET zone_id = rz.zone_id
FROM risk_zones rz
WHERE ST_Intersects(fa.geom, rz.geom);

UPDATE fire_alerts fa
SET airspace_id = az.airspace_id
FROM airspace_zones az
WHERE ST_Intersects(fa.geom, az.geom);

-- ============================================================================
-- 6. SYNTHETIC DATA -> flight_missions (250 Verification Flights)
-- ============================================================================
INSERT INTO flight_missions (
    alert_id, uav_id, pilot_license_used, ihattys_notified,
    takeoff_time, landing_time, verification_result
)
SELECT
    fa.alert_id,
    1 + (fa.alert_id % 250),
    CASE WHEN (fa.alert_id % 4) = 3 THEN 'P1' ELSE 'P2' END,
    TRUE,
    fa.alert_time + INTERVAL '4 minutes',
    fa.alert_time + INTERVAL '22 minutes',
    CASE
        WHEN fa.alert_status = 'Confirmed' THEN 'Confirmed Fire'
        ELSE 'False Alarm'
    END
FROM fire_alerts fa;

-- ============================================================================
-- 7. SYNTHETIC DATA -> fire_stations (210 Ground Firefighting Stations)
-- ============================================================================
INSERT INTO fire_stations (station_name, district, available_trucks, contact_unit, geom)
SELECT
    'Fire_Station_' || gs,
    (ARRAY['Kızılcahamam', 'Çamlıdere', 'Beypazarı', 'Nallıhan', 'Çubuk',
           'Kazan', 'Polatlı', 'Elmadağ', 'Gölbaşı', 'Çankaya',
           'Yenimahalle', 'Mamak', 'Altındağ', 'Kalecik', 'Haymana', 'Bala'])[1 + (gs % 16)],
    2 + (gs % 6),
    'OGM_ABB_Unit_' || gs,
    ST_SetSRID(ST_MakePoint(31.5 + (random() * 2.1), 39.0 + (random() * 1.4)), 4326)
FROM generate_series(1, 210) AS gs;

-- ============================================================================
-- 8. SYNTHETIC DATA -> dispatch_logs (210 Operator-Approved Ground Dispatches)
-- ============================================================================
INSERT INTO dispatch_logs (
    alert_id, fire_station_id, approved_by_operator,
    dispatch_time, arrival_time, affected_area_ha, outcome
)
SELECT
    fa.alert_id,
    1 + (gs % 210),
    TRUE,
    fa.alert_time + INTERVAL '24 minutes',
    fa.alert_time + INTERVAL '42 minutes' + ((gs % 20) * INTERVAL '1 minute'),
    ROUND((0.5 + random() * 18.5)::NUMERIC, 2),
    (ARRAY['Extinguished', 'Contained', 'Under Control'])[1 + (gs % 3)]
FROM (
    (SELECT alert_id, alert_time, ROW_NUMBER() OVER (ORDER BY alert_id) AS gs
     FROM fire_alerts
     WHERE alert_status = 'Confirmed')
    UNION ALL
    (SELECT alert_id, alert_time, 200 + ROW_NUMBER() OVER (ORDER BY alert_id) AS gs
     FROM fire_alerts
     WHERE alert_status = 'Confirmed'
     LIMIT 10)
) fa;

-- ============================================================================
-- 9. ROW COUNT CHECK (All 8 tables must have 200+ rows)
-- ============================================================================
SELECT 'risk_zones' AS table_name, COUNT(*) AS row_count FROM risk_zones
UNION ALL SELECT 'airspace_zones', COUNT(*) FROM airspace_zones
UNION ALL SELECT 'uav_stations', COUNT(*) FROM uav_stations
UNION ALL SELECT 'uav_drones', COUNT(*) FROM uav_drones
UNION ALL SELECT 'fire_alerts', COUNT(*) FROM fire_alerts
UNION ALL SELECT 'flight_missions', COUNT(*) FROM flight_missions
UNION ALL SELECT 'fire_stations', COUNT(*) FROM fire_stations
UNION ALL SELECT 'dispatch_logs', COUNT(*) FROM dispatch_logs;

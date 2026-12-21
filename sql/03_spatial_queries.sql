-- ============================================================================
-- QUERY 1 (FR1 & FR9): High-Risk CORINE 2018 Alert Triage (Spatial Join)
-- Finds fire alerts intersecting High (4) or Very High (5) CORINE risk zones.
-- ============================================================================
SELECT
    fa.alert_id,
    fa.source_type,
    fa.anon_source_code,
    fa.alert_status,
    rz.corine_code,
    rz.land_cover_type,
    rz.risk_score
FROM fire_alerts fa
JOIN risk_zones rz
  ON ST_Intersects(fa.geom, rz.geom)
WHERE rz.risk_score >= 4
ORDER BY rz.risk_score DESC, fa.alert_time DESC
LIMIT 15;

-- ============================================================================
-- QUERY 2 (FR2 & FR10): SHGM İHATTYS Airspace Safety Check
-- Identifies alerts falling inside Red or Orange zones requiring permission.
-- ============================================================================
SELECT
    fa.alert_id,
    fa.alert_time,
    az.zone_name,
    az.ihattys_color,
    az.max_altitude_m,
    az.permission_req
FROM fire_alerts fa
JOIN airspace_zones az
  ON ST_Intersects(fa.geom, az.geom)
WHERE az.ihattys_color IN ('Red', 'Orange')
ORDER BY az.ihattys_color DESC, fa.alert_time DESC
LIMIT 15;

-- ============================================================================
-- QUERY 3 (FR3, FR7, FR8): Nearest Feasible Standby UAV Selection
-- Uses EPSG:32636 for metric distance and applies Okta et al. (2026) checks
-- (comm_range_km and round-trip flight time <= max_flight_time_min).
-- ============================================================================
WITH target_alert AS (
    SELECT alert_id, geom
    FROM fire_alerts
    WHERE alert_id = 1
)
SELECT
    ta.alert_id,
    ud.uav_id,
    ud.model_name,
    ud.uav_class,
    us.station_name,
    us.district,
    ud.battery_pct,
    ud.required_license,
    ROUND((ST_Distance(ST_Transform(us.geom, 32636), ST_Transform(ta.geom, 32636)) / 1000.0)::NUMERIC, 2) AS distance_km,
    ROUND(((2 * (ST_Distance(ST_Transform(us.geom, 32636), ST_Transform(ta.geom, 32636)) / 1000.0) / ud.cruising_speed_kmh) * 60)::NUMERIC, 1) AS est_roundtrip_min
FROM target_alert ta
CROSS JOIN uav_drones ud
JOIN uav_stations us ON ud.station_id = us.station_id
WHERE ud.status = 'Standby'
  AND ud.battery_pct >= 50
  AND (ST_Distance(ST_Transform(us.geom, 32636), ST_Transform(ta.geom, 32636)) / 1000.0) <= ud.comm_range_km
  AND ((2 * (ST_Distance(ST_Transform(us.geom, 32636), ST_Transform(ta.geom, 32636)) / 1000.0) / ud.cruising_speed_kmh) * 60) <= ud.max_flight_time_min
ORDER BY distance_km ASC
LIMIT 5;

-- ============================================================================
-- QUERY 4 (FR5): Nearest Available Ground Fire Station for Confirmed Fire
-- Finds the 5 closest fire stations with available trucks using EPSG:32636.
-- ============================================================================
WITH target_fire AS (
    SELECT alert_id, geom
    FROM fire_alerts
    WHERE alert_status = 'Confirmed'
    ORDER BY alert_id ASC
    LIMIT 1
)
SELECT
    tf.alert_id,
    fs.fire_station_id,
    fs.station_name,
    fs.district,
    fs.available_trucks,
    ROUND((ST_Distance(ST_Transform(fs.geom, 32636), ST_Transform(tf.geom, 32636)) / 1000.0)::NUMERIC, 2) AS distance_km
FROM target_fire tf
CROSS JOIN fire_stations fs
WHERE fs.available_trucks > 0
ORDER BY distance_km ASC
LIMIT 5;

-- ============================================================================
-- QUERY 5 (FR6 – SDG 13): Verification Efficiency & False-Alarm Rate
-- Calculates false-alarm rate and average verification/response times (min).
-- ============================================================================
SELECT
    COUNT(*) AS total_missions,
    SUM(CASE WHEN fm.verification_result = 'Confirmed Fire' THEN 1 ELSE 0 END) AS confirmed_fires,
    SUM(CASE WHEN fm.verification_result = 'False Alarm' THEN 1 ELSE 0 END) AS false_alarms,
    ROUND(100.0 * SUM(CASE WHEN fm.verification_result = 'False Alarm' THEN 1 ELSE 0 END) / COUNT(*), 2) AS false_alarm_rate_pct,
    ROUND(AVG(EXTRACT(EPOCH FROM (fm.landing_time - fa.alert_time)) / 60.0)::NUMERIC, 1) AS avg_verification_time_min,
    ROUND(AVG(EXTRACT(EPOCH FROM (dl.arrival_time - dl.dispatch_time)) / 60.0)::NUMERIC, 1) AS avg_ground_response_min
FROM flight_missions fm
JOIN fire_alerts fa ON fm.alert_id = fa.alert_id
LEFT JOIN dispatch_logs dl ON fa.alert_id = dl.alert_id;

-- ============================================================================
-- QUERY 6 (FR6 – SDG 15): Affected Forest & Land-Cover Area Summary
-- Summarizes confirmed fire counts and affected hectares by CORINE class.
-- ============================================================================
SELECT
    rz.corine_code,
    rz.land_cover_type,
    rz.risk_score,
    COUNT(dl.dispatch_id) AS confirmed_dispatches,
    ROUND(SUM(dl.affected_area_ha)::NUMERIC, 2) AS total_affected_ha,
    ROUND(AVG(dl.affected_area_ha)::NUMERIC, 2) AS avg_affected_ha
FROM dispatch_logs dl
JOIN fire_alerts fa ON dl.alert_id = fa.alert_id
JOIN risk_zones rz ON fa.zone_id = rz.zone_id
WHERE dl.approved_by_operator = TRUE
GROUP BY rz.corine_code, rz.land_cover_type, rz.risk_score
ORDER BY total_affected_ha DESC;

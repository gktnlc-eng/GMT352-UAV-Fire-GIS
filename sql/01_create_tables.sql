-- Enable PostGIS extension
CREATE EXTENSION IF NOT EXISTS postgis;

-- 1. CORINE 2018 Risk Zones (MultiPolygon)
CREATE TABLE risk_zones (
    zone_id SERIAL PRIMARY KEY,
    corine_code VARCHAR(10) NOT NULL,
    land_cover_type VARCHAR(150),
    risk_score INT CHECK (risk_score BETWEEN 1 AND 5),
    area_ha NUMERIC(12, 2),
    geom GEOMETRY(MultiPolygon, 4326)
);

-- 2. SHGM İHATTYS Airspace Zones (Polygon)
CREATE TABLE airspace_zones (
    airspace_id SERIAL PRIMARY KEY,
    zone_name VARCHAR(100) NOT NULL,
    ihattys_color VARCHAR(20) CHECK (ihattys_color IN ('Green', 'Orange', 'Red')),
    max_altitude_m INT,
    permission_req BOOLEAN DEFAULT FALSE,
    geom GEOMETRY(Polygon, 4326)
);

-- 3. Multi-Center UAV Standby Stations (Point)
CREATE TABLE uav_stations (
    station_id SERIAL PRIMARY KEY,
    station_name VARCHAR(100) NOT NULL,
    district VARCHAR(50),
    capacity INT,
    charging_pads INT,
    geom GEOMETRY(Point, 4326)
);

-- 4. UAV Inventory & Feasibility Attributes
CREATE TABLE uav_drones (
    uav_id SERIAL PRIMARY KEY,
    station_id INT NOT NULL REFERENCES uav_stations(station_id),
    model_name VARCHAR(100) NOT NULL,
    uav_class VARCHAR(50),
    comm_range_km NUMERIC(6, 2),
    max_flight_time_min INT,
    cruising_speed_kmh NUMERIC(6, 2),
    battery_pct INT CHECK (battery_pct BETWEEN 0 AND 100),
    required_license VARCHAR(10) CHECK (required_license IN ('P1', 'P2')),
    status VARCHAR(30) CHECK (status IN ('Standby', 'Dispatched', 'Charging', 'Maintenance'))
);

-- 5. Incoming Anonymized Fire Alerts (Point)
CREATE TABLE fire_alerts (
    alert_id SERIAL PRIMARY KEY,
    zone_id INT REFERENCES risk_zones(zone_id),
    airspace_id INT REFERENCES airspace_zones(airspace_id),
    source_type VARCHAR(30) CHECK (source_type IN ('Watchtower', 'Satellite', 'Citizen')),
    anon_source_code VARCHAR(50) NOT NULL,
    alert_time TIMESTAMP NOT NULL,
    alert_status VARCHAR(30) CHECK (alert_status IN ('Pending', 'Verifying', 'Confirmed', 'False Alarm', 'Closed')),
    geom GEOMETRY(Point, 4326)
);

-- 6. Verification Flight Missions
CREATE TABLE flight_missions (
    mission_id SERIAL PRIMARY KEY,
    alert_id INT NOT NULL REFERENCES fire_alerts(alert_id),
    uav_id INT NOT NULL REFERENCES uav_drones(uav_id),
    pilot_license_used VARCHAR(10) CHECK (pilot_license_used IN ('P1', 'P2')),
    ihattys_notified BOOLEAN DEFAULT FALSE,
    takeoff_time TIMESTAMP,
    landing_time TIMESTAMP,
    verification_result VARCHAR(30) CHECK (verification_result IN ('Confirmed Fire', 'False Alarm', 'In Progress'))
);

-- 7. Ground Firefighting Stations (Point)
CREATE TABLE fire_stations (
    fire_station_id SERIAL PRIMARY KEY,
    station_name VARCHAR(100) NOT NULL,
    district VARCHAR(50),
    available_trucks INT,
    contact_unit VARCHAR(100),
    geom GEOMETRY(Point, 4326)
);

-- 8. Operator-Approved Ground Dispatch Logs
CREATE TABLE dispatch_logs (
    dispatch_id SERIAL PRIMARY KEY,
    alert_id INT NOT NULL REFERENCES fire_alerts(alert_id),
    fire_station_id INT NOT NULL REFERENCES fire_stations(fire_station_id),
    approved_by_operator BOOLEAN NOT NULL DEFAULT TRUE,
    dispatch_time TIMESTAMP,
    arrival_time TIMESTAMP,
    affected_area_ha NUMERIC(10, 2),
    outcome VARCHAR(50)
);

-- Spatial Indexes (GIST) for fast spatial queries
CREATE INDEX idx_risk_zones_geom ON risk_zones USING GIST (geom);
CREATE INDEX idx_airspace_zones_geom ON airspace_zones USING GIST (geom);
CREATE INDEX idx_uav_stations_geom ON uav_stations USING GIST (geom);
CREATE INDEX idx_fire_alerts_geom ON fire_alerts USING GIST (geom);
CREATE INDEX idx_fire_stations_geom ON fire_stations USING GIST (geom);

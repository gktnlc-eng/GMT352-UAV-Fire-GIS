# GMT 352 – On-Demand UAV-Assisted Forest Fire Verification & Response GIS

**Course:** GMT 352 – Geographical Information Systems (Hacettepe University, Department of Geomatics Engineering)  
**Instructor:** Dr. Berk Anbaroğlu  
**Student:** Göktuğ Nalçacı (2230674042)  
**Study Area:** Ankara Province, Türkiye  

---

## Project Roadmap

- [x] **Week 1 (8 December 2026):** Active GitHub repository, UN SDG investigation, problem definition, legal/ethical review, mini-world, stakeholders, and Requirements – I.
- [x] **Week 2 (15 December 2026):** Requirements – II, Scopus literature review, ER diagram (5+ entities), and 3 UML diagrams (Use-Case, Class, State-Machine/Sequence).
- [X] **Week 3 (22 December 2026):** PostgreSQL/PostGIS database realization (real CORINE 2018 integration + 200+ synthetic rows per table) and 5+ spatial SQL queries.
- [ ] **Final (27 December 2026):** Final project report (max 10 pages) uploaded to Hadi.

---

## 1. Problem Definition

Forest fires spread very quickly, so the first few minutes after an alert are critical for protecting both nature and nearby settlements. Currently, initial fire alerts come from watchtowers, satellite thermal data, or citizen calls, but many of these reports turn out to be false alarms such as controlled agricultural burning, fog, or dust. Sending fire trucks or helicopters to every unverified alert wastes time and resources. On the other hand, keeping Unmanned Aerial Vehicles (UAVs) flying 24/7 for continuous patrol is not realistic because of limited battery life, high maintenance costs, and the need for constant pilot and charging support.

To solve this problem, I am designing an on-demand, UAV-assisted geospatial database system for forest fire verification and response. Instead of continuous patrols, UAVs wait on standby at designated stations. When an alert arrives, the system checks the land cover risk using CORINE 2018 data, dispatches the nearest available UAV to verify the alert with a thermal camera, and sends the closest ground response teams only when a real fire is confirmed.

---

## 2. Linkage with UN Sustainable Development Goals (SDGs)

This system directly supports two UN Sustainable Development Goals and helps measure their official indicators using spatial data:

- **SDG 15 – Life on Land (Primary Goal):** Targets 15.1 and 15.2 focus on protecting forest ecosystems and promoting sustainable forest management. By recording confirmed fire locations, affected areas (in hectares), and response outcomes on CORINE 2018 forest polygons, the database helps track **Indicator 15.1.1** (*Forest area as a proportion of total land area*) and **Indicator 15.2.1** (*Progress towards sustainable forest management*).
- **SDG 13 – Climate Action (Supporting Goal):** Target 13.1 aims to strengthen resilience and adaptive capacity to climate-related hazards and natural disasters. By reducing false-alarm delays and logging alert-to-verification and response times, the system helps local authorities implement practical disaster risk reduction workflows (**Indicator 13.1.3**) and supports efforts to reduce the number of people affected by wildfire disasters (**Indicator 13.1.1**).

---

## 3. Legal and Ethical Aspects

Because this system manages UAV verification flights and emergency location data, its design must follow national aviation laws, data protection rules, and international ethical guidelines:

- **Aviation Regulations (SHGM – SHT-İHA, 2026):** Although disaster-response UAVs operated directly by AFAD are exempt under Article 2(3), civil and institutional fire-monitoring operations fall under the Turkish Directorate General of Civil Aviation (SHGM) SHT-İHA Instruction. Under this regulation, airspace is managed digitally through **İHATTYS** using Green, Red, and Orange zones (Article 12), and pilots must hold valid **P1** (commercial VLOS) or **P2** (long-range BVLOS and autonomous) licenses depending on mission distance (Articles 6, 15). Crucially for a GIS database, Article 12(4)–(5) states that restricted zone data is published in a standard digital format and operators are responsible for loading updated zones into the UAV's **geo-awareness** system. In addition, P2 missions require pre-flight route/altitude notifications and post-flight logs in İHATTYS (Article 22), safe recovery routes away from populated areas if the control link is lost (Article 18), and protection of mission data against unauthorized access (Article 26).
- **Privacy and Personal Data Protection (KVKK Law No. 6698):** SHT-İHA itself cites Law No. 6698 (KVKK) as a legal basis (Article 3). Forest edges often include villages, farms, and private houses where thermal or optical cameras could accidentally record people or vehicles. Under KVKK Article 4(2), collected data must stay limited and proportional to its purpose and be kept only as long as necessary. While emergency protection of life and physical safety allows data processing without explicit consent (Article 5(2)(b)), non-essential personal imagery and citizen reporter identities must be deleted or anonymized once verification is finished (Articles 3(1)(b), 7), with proper security controls in place (Article 12).
- **Ethical Principles (UNESCO AI Ethics Recommendation, 2021):** Even though this system supports decision-making with automated spatial checks and thermal alerts, it follows three core UNESCO principles. First, **human oversight and determination** (Paragraphs 26, 35–36): in life-and-death emergency decisions, the system only assists operators, and final dispatch responsibility stays with authorized human staff. Second, **privacy by design and no mass surveillance** (Paragraphs 26, 32–34): drones are not used for general monitoring of civilians. Third, **resource efficiency for environmental monitoring** (Paragraphs 85–86): choosing an on-demand verification model instead of 24/7 patrols avoids unnecessary energy consumption and battery waste.

---

## 4. Mini-World Definition

The mini-world of this project covers on-demand UAV-assisted forest fire verification and initial response management across **Ankara province** (focusing on forest, transitional woodland-shrub, and rural-urban fringe areas).

- **Inside the system boundary:** Incoming fire alerts (from watchtowers, satellites, or anonymized citizen reports), land-cover fire risk zones derived from real **CORINE 2018** polygons, SHGM restricted airspace zones (Green/Red/Orange), standby UAV stations and drone inventory (battery status, sensor type, license requirement), verification flight missions, thermal detection results, and ground firefighting stations with dispatch logs.
- **Outside the system boundary:** Real-time video streaming storage, detailed fire-spread physics simulations, financial accounting, and personnel payroll management.

---

## 5. Stakeholders (Actors) and How the System Serves Them

| Stakeholder (Actor) | Role & How the System Serves Them |
| :--- | :--- |
| **Fire Operations Dispatch Operator** *(Primary User)* | Receives incoming alerts, checks the CORINE 2018 risk level and airspace zone at the alert coordinate, assigns the nearest available UAV for verification, reviews the thermal confirmation result, and approves ground team dispatch. |
| **Licensed UAV Pilot (P1 / P2)** | Receives mission coordinates, checks updated SHGM İHATTYS airspace restrictions (geo-awareness), conducts the verification flight, logs whether the alert is a real fire or false alarm, and updates UAV status (ready, charging, maintenance) after landing. |
| **Firefighting Team Leader** | Receives confirmed fire coordinates, estimated affected land cover, and access details only after UAV verification (preventing wasted trips to false alarms), and records intervention status and outcome. |
| **Alert Sources (Watchtowers / Citizens / Satellites)** | Submit initial smoke or heat alerts with coordinates and timestamps. Citizen details remain anonymized while their reports help trigger rapid verification. |
| **GIS / System Administrator** | Maintains the PostGIS database, updates CORINE 2018 and SHGM restricted zone layers, manages user access roles, and generates summary reports for SDG 15 and SDG 13 monitoring. |

---

## 6. Initial System Requirements (Requirements – I)

### Functional Requirements (FR)
- **FR1 – Alert Logging & Risk Matching:** The system shall store each incoming fire alert with its geographic coordinates, timestamp, and source type, and automatically match it with the intersecting CORINE 2018 land-cover risk zone.
- **FR2 – Airspace Safety Check:** Before a flight is assigned, the system shall check whether the target area falls inside an SHGM Green, Red, or Orange zone so the operator knows if special permission or a P2 license is required.
- **FR3 – Nearest Available UAV Selection:** The system shall identify the closest UAV that is currently on standby, has sufficient battery level, and is within operational range of the alert location.
- **FR4 – Mission & Verification Recording:** The system shall log every verification flight (start/end time, assigned UAV, pilot license level, and flight status) and record the thermal verification outcome (Confirmed Fire or False Alarm).
- **FR5 – Ground Team Dispatch:** When a fire is confirmed by human approval, the system shall find the nearest available fire station and log the dispatch and response times.
- **FR6 – SDG Reporting Queries:** The system shall support spatial and summary queries to calculate false-alarm rates, average verification/response times (SDG 13), and affected forest/woodland areas (SDG 15).

### Non-Functional Requirements (NFR)
- **NFR1 – Spatial Standard:** All geographic data shall be stored in PostgreSQL/PostGIS using a consistent Coordinate Reference System (WGS 84 / EPSG:4326 for storage and projected metric coordinates such as EPSG:32636 for accurate distance and area calculations).
- **NFR2 – Data Privacy & Security:** Caller identities shall be anonymized, non-essential imagery shall not be stored in the database, and access shall be role-based in line with KVKK Articles 4, 7, and 12.
- **NFR3 – Regulatory Compliance:** The database structure shall support SHGM SHT-İHA fields (pilot license level P1/P2, İHATTYS zone status, and flight notification log).
- **NFR4 – Operational Efficiency:** The workflow shall prioritize on-demand verification flights rather than continuous patrolling to keep battery usage and operational workload realistic.

---

## 7. Literature Review (Scopus Reference)

To ground the database design in recent geospatial research, I reviewed the Scopus-indexed study by **Okta et al. (2026)**, *"A GIS-based forest fire risk mapping and UAV deployment planning: the case of Izmir"* (*International Journal of Environmental Science and Technology*, 23:251). In their study, the authors combined environmental, topographic, meteorological, human-related, and **CORINE Land Cover 2018** layers in GIS to generate a 5-level forest fire risk map. They then compared single-center and multi-center UAV deployment strategies using K-Means clustering and Least Cost Path (LCP) routing across three UAV cost classes (high-cost, mid-range, and low-cost).

Their key findings directly shaped four parts of my system design:
- **Multi-Center UAV Stations:** Okta et al. (2026) showed that distributing UAVs across multiple regional centers reduced total flight times by 61% to 81% compared to a single central base. Therefore, my database models multiple standby `UAV_Stations` spread across Ankara instead of a single hub.
- **Mid-Range UAVs and Feasibility Attributes:** The study found that low-cost UAVs fail to cover wide areas due to short range, while high-cost military UAVs are economically inefficient. Mid-range UAVs offered the best operational balance. Based on their feasibility checks, my `UAV_Drones` entity explicitly stores `uav_class`, `max_flight_time_min`, `comm_range_km`, and `cruising_speed_kmh` so SQL queries can filter out infeasible drones before dispatch.
- **CORINE 2018 Risk Classification:** Following their risk-rating approach (1 to 5 scale from Very Low to Very High), I assign standardized fire risk levels to real CORINE 2018 land-cover polygons in Ankara.
- **Addressing the Static Limitation:** The authors noted that their model relies on static layers and suggested integrating real-time monitoring in future work. My database addresses this gap by combining static CORINE risk zones with dynamic, on-demand `Fire_Alerts` and `Flight_Missions` tables.
  
---

## 8. Detailed System Requirements (Requirements – II)

Building on the initial requirements from Week 1, the findings of **Okta et al. (2026)**, and **SHGM SHT-İHA (2026)** rules, this section defines the detailed functional and database requirements that directly guide the ER and UML diagrams.

### Refined Functional & Operational Requirements
- **FR7 – Multi-Center Station Allocation:** Based on Okta et al. (2026), UAVs shall be stationed across multiple regional standby bases (`UAV_Stations`) in Ankara rather than a single central hub to reduce verification flight times.
- **FR8 – UAV Technical Feasibility Check:** Before assigning a UAV to an alert, the system shall check not only standby status and battery level, but also whether the distance to the alert is within the drone's communication range (`comm_range_km`) and whether the round-trip flight time (using `cruising_speed_kmh`) fits within `max_flight_time_min`.
- **FR9 – Five-Level CORINE Risk Scoring:** Each real CORINE 2018 polygon in `Risk_Zones` shall store a standardized fire risk score from **1 (Very Low)** to **5 (Very High)**, prioritizing forest and transitional woodland-shrub classes during alert triage.
- **FR10 – Pilot License & İHATTYS Rule Check:** Before dispatch, the system shall verify that the assigned mission matches the required SHGM pilot license level (`P1` for short-range VLOS, `P2` for long-range BVLOS/autonomous) and flag whether İHATTYS flight permission is needed for Red or Orange airspace zones.

### Data & Database Requirements (DR)
- **DR1 – Core Spatial Entities & Real Data:** The relational database shall include at least five interconnected entities and integrate real **CORINE 2018** polygons for Ankara as the `Risk_Zones` layer.
- **DR2 – Geometry Types:** Spatial tables shall use explicit PostGIS geometry types: `Polygon` / `MultiPolygon` for `Risk_Zones` and `Airspace_Zones`, and `Point` for `Fire_Alerts`, `UAV_Stations`, and `Fire_Stations`.
- **DR3 – Referential Integrity & Volume:** Every table shall have a unique Primary Key (PK), enforce Foreign Key (FK) links so no mission or dispatch exists without a valid alert, and support at least 200 records per table for testing.
- **DR4 – Privacy & Human-in-the-Loop Fields:** Citizen alert records shall store only an anonymized source code (no personal names or phone numbers, per KVKK), and ground dispatch records shall require an explicit human operator approval flag (`approved_by_operator`).
  
---

## 9. System Design Diagrams

### 9.1 Entity-Relationship (ER) Diagram

The Entity-Relationship (ER) diagram consists of eight normalized entities (exceeding the minimum five-entity requirement) that connect static spatial reference layers (`Risk_Zones` from CORINE 2018 and `Airspace_Zones` from SHGM İHATTYS) with dynamic operational tables (`Fire_Alerts`, `UAV_Stations`, `UAV_Drones`, `Flight_Missions`, `Fire_Stations`, and `Dispatch_Logs`). Foreign key constraints ensure referential integrity so that no flight mission or ground dispatch can be logged without a valid alert, while anonymized source codes and human approval flags enforce KVKK and UNESCO ethical rules.

![Entity-Relationship Diagram](diagrams/er_diagram.jpg)


### 9.2 Use-Case Diagram

The Use-Case diagram maps the five system stakeholders to the core functional requirements (`FR1–FR10`). It illustrates how incoming alerts from anonymized sources trigger automated CORINE 2018 risk matching (`<<include>>`), how mission assignment enforces SHGM İHATTYS airspace checks and UAV technical feasibility (`<<include>>`), and how special flight permissions are requested only when an alert falls inside a Red or Orange zone (`<<extend>>`). Human-in-the-loop oversight is preserved by requiring the Dispatch Operator to review the thermal verification result before dispatching ground firefighting teams.

![Use-Case Diagram](diagrams/use_case_diagram.png)


### 9.3 Class Diagram

The Class diagram extends the ER model into an object-oriented structure by adding system methods and explicit UML relationships. It applies **inheritance** (`IS-A`) by grouping `RiskZone` (CORINE 2018) and `AirspaceZone` (SHGM İHATTYS) under an abstract `SpatialZone` superclass that handles spatial intersection checks. It also models **aggregation** (`HAS`) between `UAVStation` and `UAVDrone`, alongside standard **associations** with multiplicities (`1` to `0..*`) connecting alerts, verification flight missions, fire stations, and operator-approved dispatch logs.

![Class Diagram](diagrams/class_diagram.png)


### 9.4 Sequence Diagram

The Sequence diagram models the end-to-end time-ordered workflow of an on-demand verification incident across the system actors and the PostGIS database. It traces how an anonymized alert triggers CORINE 2018 risk matching, SHGM İHATTYS airspace checks (with an optional `opt` block for Red/Orange flight permissions), and UAV technical feasibility filtering before mission assignment. After the pilot logs the thermal verification outcome, an `alt` decision block ensures that ground firefighting teams are dispatched only when a real fire is confirmed and explicitly approved by the human Dispatch Operator, preventing unnecessary deployments on false alarms.

![Sequence Diagram](diagrams/sequence_diagram.png)


## 10. Database Realization & Spatial Queries (PostgreSQL / PostGIS)

The logical design was realized in PostgreSQL 17 with PostGIS (`uav_fire_gis`, CRS `EPSG:4326` for storage and `EPSG:32636` for metric distance calculations). All 8 normalized tables were created with Primary/Foreign Key constraints and `GIST` spatial indexes (`sql/01_create_tables.sql`). Real Ankara CORINE 2018 polygons (`14,266` rows) were integrated into `risk_zones` with English land-cover labels and 1–5 fire risk scores, while the remaining 7 operational tables were populated with `210–250` synthetic records each (`sql/02_insert_data.sql`).

Six spatial and analytical SQL queries (`sql/03_spatial_queries.sql`) were executed and verified in pgAdmin:
- **Q1 (`FR1`, `FR9`):** Spatial join (`ST_Intersects`) triaging alerts inside High (4) and Very High (5) CORINE risk zones.
- **Q2 (`FR2`, `FR10`):** Airspace safety check flagging alerts inside SHGM İHATTYS Red and Orange zones requiring flight permission.
- **Q3 (`FR3`, `FR7`, `FR8`):** Nearest feasible standby UAV selection using `ST_Distance` in `EPSG:32636` with communication range and round-trip flight time checks (Okta et al., 2026).
- **Q4 (`FR5`):** Nearest available ground fire station selection for confirmed fires.
- **Q5 (`FR6` – SDG 13):** Verification efficiency summary showing a `19.23%` false-alarm rate, `22.0 min` average UAV verification time, and `27.3 min` average ground response time.
- **Q6 (`FR6` – SDG 15):** Affected land-cover area summary (in hectares) grouped by CORINE 2018 class and risk score.

  
## References

- United Nations. (2026). *Global Indicator Framework for the Sustainable Development Goals and Targets of the 2030 Agenda for Sustainable Development* (A/RES/71/313, E/CN.3/2026/12). UN Statistics Division.
- Directorate General of Civil Aviation (SHGM). (2026). *İnsansız Hava Aracı Sistemleri Talimatı (SHT-İHA)*. Republic of Türkiye.
- Republic of Türkiye. (2016). *6698 Sayılı Kişisel Verilerin Korunması Kanunu (KVKK)* (including amendments under Law No. 7499, 2024). Official Gazette No. 29677.
- UNESCO. (2021). *Recommendation on the Ethics of Artificial Intelligence*. United Nations Educational, Scientific and Cultural Organization.
- Okta, K., Oturakçı, M., Eliiyi, D. T., Ekinci, E., & Eliiyi, U. (2026). A GIS-based forest fire risk mapping and UAV deployment planning: the case of Izmir. *International Journal of Environmental Science and Technology*, 23:251. https://doi.org/10.1007/s13762-026-07042-2

-- DATA CONSOLIDATION -- 

CREATE TABLE cyclistic_year AS 
SELECT * 
FROM cyclistic_db.jan26
UNION ALL 
SELECT * FROM cyclistic_db.feb26
UNION ALL 
SELECT * FROM cyclistic_db.dec25
UNION ALL
SELECT * FROM cyclistic_db.nov25
UNION ALL 
SELECT * FROM cyclistic_db.oct25
UNION ALL 
SELECT * FROM cyclistic_db.sept25
UNION ALL
SELECT * FROM cyclistic_db.aug25
UNION ALL
SELECT * FROM cyclistic_db.jul25
UNION ALL 
SELECT * FROM cyclistic_db.jun25
UNION ALL 
SELECT * FROM cyclistic_db.may25
UNION ALL 
SELECT * FROM cyclistic_db.apr25
UNION ALL 
SELECT * FROM cyclistic_db.mar25
;


SELECT *
FROM cyclistic_db.cyclistic_year;

-- Verification & Cleaning -- 

SELECT COUNT(*) AS total_rows,
COUNT(DISTINCT ride_id) AS unique_rides,
SUM(CASE WHEN start_station_name IS NULL OR start_station_name = ' ' THEN 1 ELSE 0 END) AS missing_start_stations
FROM cyclistic_db.cyclistic_year;

-- CONFIRMING DUPLICATES --

SELECT ride_id, COUNT(*)
FROM cyclistic_db.cyclistic_year
GROUP BY ride_id
HAVING COUNT(*) > 1
LIMIT 10;

SELECT * FROM cyclistic_db.cyclistic_year
WHERE ride_id = 'DE3CE2C58D219AE8'
;

-- CREATING A CLEAN TABLE -- 


CREATE TABLE cyclistic_db.cyclistic_cleaned AS 
SELECT DISTINCT ride_id, rideable_type, member_casual,
STR_TO_DATE(started_at, '%Y-%m-%d %H:%i:%s.%f') AS start_time,
STR_TO_DATE(ended_at, '%Y-%m-%d %H:%i:%s.%f') AS end_time,
TIMESTAMPDIFF(MINUTE, STR_TO_DATE(started_at, '%Y-%m-%d %H:%i:%s.%f'),
STR_TO_DATE(ended_at, '%Y-%m-%d %H:%i:%s.%f')) AS ride_length_m,
DAYOFWEEK(STR_TO_DATE(started_at, '%Y-%m-%d %H:%i:%s.%f')) AS day_of_week
FROM cyclistic_db.cyclistic_year
WHERE TIMESTAMPDIFF(MINUTE, STR_TO_DATE(started_at, '%Y-%m-%d %H:%i:%s.%f'),
STR_TO_DATE(ended_at, '%Y-%m-%d %H:%i:%s.%f')) > 1 AND 
TIMESTAMPDIFF(MINUTE, STR_TO_DATE(started_at, '%Y-%m-%d %H:%i:%s.%f'),
STR_TO_DATE(ended_at, '%Y-%m-%d %H:%i:%s.%f')) < 1440;


SELECT * FROM cyclistic_db.cyclistic_cleaned;


-- Average Time Ride -- 

SELECT 
member_casual, COUNT(*) AS total_rides, 
AVG(ride_length_m) AS avg_ride_duratrion_mins
FROM cyclistic_db.cyclistic_cleaned
GROUP BY member_casual;

-- Day of the week pattern --
SELECT member_casual, day_of_week, COUNT(*) AS number_of_rides
FROM cyclistic_db.cyclistic_cleaned
GROUP BY member_casual, day_of_week
ORDER BY member_casual, day_of_week;


-- Bike Prefrence --

SELECT member_casual, rideable_type, COUNT(*) AS ride_count
FROM cyclistic_db.cyclistic_cleaned
GROUP BY member_casual, rideable_type;


-- The "Where" (Station Analysis) --

SELECT 
start_station_name, member_casual, COUNT(*) AS total_rides
FROM cyclistic_db.cyclistic_year
WHERE start_station_name IS NOT NULL AND 
TRIM(start_station_name) != ' '
AND length(start_station_name) > 1
GROUP BY start_station_name, member_casual
ORDER BY total_rides DESC
LIMIT 10
;

SELECT 
start_station_name, COUNT(*) AS casual_ride_count
FROM cyclistic_db.cyclistic_year
WHERE member_casual = 'casual'
AND TRIM(start_station_name) != ' '
AND length(start_station_name) > 1
AND start_station_name IS NOT NULL
GROUP BY start_station_name
ORDER BY casual_ride_count DESC
LIMIT 10; 



SELECT 
MONTH(start_time) AS month,
member_casual, day_of_week, AVG(ride_length_m) AS avg_duration,
COUNT(*) AS total_trips
FROM cyclistic_db.cyclistic_cleaned
GROUP BY month, member_casual,day_of_week;
































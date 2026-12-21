SELECT TABLE_NAME
FROM information_schema.tables
WHERE TABLE_SCHEMA = 'sky_routes';

CREATE DATABASE IF NOT EXISTS sky_routes;
USE sky_routes;

-- CHECK TABLE
SHOW TABLES;

-- COUNT TOTAL RECORDS
SELECT COUNT(*) AS TotalRecords
FROM airlinairline_routes;

-- 1. TOP 10 FREQUENT ROUTES
SELECT RouteCode, Origin, Destination,
       COUNT(*) AS TotalFlights
FROM airlinairline_routes
GROUP BY RouteCode, Origin, Destination
ORDER BY TotalFlights DESC
LIMIT 10;

-- 2. AVERAGE REVENUE, COST AND PROFIT
SELECT RouteCode,
       AVG(Revenue) AS AvgRevenue,
       AVG(OperationalCost) AS AvgCost,
       AVG(Revenue - OperationalCost) AS AvgProfit
FROM airlinairline_routes
GROUP BY RouteCode
ORDER BY AvgProfit DESC;

-- 3. UNDERPERFORMING ROUTES
SELECT RouteCode,
       AVG(Revenue - OperationalCost) AS AvgProfit
FROM airlinairline_routes
GROUP BY RouteCode
HAVING AVG(Revenue - OperationalCost) < 0
ORDER BY AvgProfit;

-- 4. SEAT OCCUPANCY
SELECT RouteCode,
       ROUND(SUM(SeatsSold) * 100.0 /
       NULLIF(SUM(SeatsAvailable), 0), 2) AS OccupancyPercentage
FROM airlinairline_routes
GROUP BY RouteCode
ORDER BY OccupancyPercentage DESC;

-- 5. MONTHLY PROFIT
SELECT DATE_FORMAT(FlightDate, '%Y-%m') AS Month,
       SUM(Revenue) AS TotalRevenue,
       SUM(OperationalCost) AS TotalCost,
       SUM(Revenue - OperationalCost) AS TotalProfit
FROM airlinairline_routes
GROUP BY Month
ORDER BY Month;

-- 6. DOMESTIC VS INTERNATIONAL
SELECT
    CASE
        WHEN Origin IN ('JFK','LAX','ORD','ATL','DFW','SFO','MIA','SEA','BOS','DEN')
         AND Destination IN ('JFK','LAX','ORD','ATL','DFW','SFO','MIA','SEA','BOS','DEN')
        THEN 'Domestic'
        ELSE 'International'
    END AS RouteType,
    COUNT(*) AS TotalFlights,
    AVG(Revenue) AS AvgRevenue,
    AVG(OperationalCost) AS AvgCost
FROM airlinairline_routes
GROUP BY RouteType;

-- 7. REVENUE PER MINUTE RANKING
SELECT RouteCode,
       ROUND(SUM(Revenue) /
       NULLIF(SUM(FlightDurationMins), 0), 2) AS RevenuePerMinute,
       DENSE_RANK() OVER (
           ORDER BY SUM(Revenue) /
           NULLIF(SUM(FlightDurationMins), 0) DESC
       ) AS RouteRank
FROM airlinairline_routes
GROUP BY RouteCode
ORDER BY RouteRank;

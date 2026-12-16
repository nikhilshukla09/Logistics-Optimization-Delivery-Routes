 create database flipkart_logistics;
 use flipkart_logistics;
 
show tables;

DESC orders;
DESC routes;
DESC warehouses;
DESC delivery_agents;
DESC shipment_tracking;

ALTER TABLE routes
MODIFY Route_ID VARCHAR(20);

ALTER TABLE warehouses
MODIFY Warehouse_ID VARCHAR(20);

ALTER TABLE delivery_agents
MODIFY Agent_ID VARCHAR(20);

ALTER TABLE shipment_tracking
MODIFY Tracking_ID VARCHAR(20),
MODIFY Order_ID VARCHAR(20),
MODIFY Checkpoint VARCHAR(100);


ALTER TABLE orders
MODIFY Order_ID VARCHAR(20),
MODIFY Warehouse_ID VARCHAR(20),
MODIFY Route_ID VARCHAR(20),
MODIFY Agent_ID VARCHAR(20);

SELECT Route_ID, COUNT(*)
FROM routes
GROUP BY Route_ID
HAVING COUNT(*) > 1;

SELECT Agent_ID, COUNT(*)
FROM delivery_agents
GROUP BY Agent_ID
HAVING COUNT(*) > 1;

SELECT Warehouse_ID, COUNT(*)
FROM warehouses
GROUP BY Warehouse_ID
HAVING COUNT(*) > 1;

SELECT Tracking_ID, COUNT(*)
FROM shipment_tracking
GROUP BY Tracking_ID
HAVING COUNT(*) > 1;

SELECT Order_ID, COUNT(*)
FROM orders
GROUP BY Order_ID
HAVING COUNT(*) > 1;

ALTER TABLE warehouses
ADD PRIMARY KEY (Warehouse_ID);

alter table orders
ADD PRIMARY KEY (order_ID);

ALTER TABLE delivery_agents
ADD PRIMARY KEY (Agent_ID);

ALTER TABLE shipment_tracking
ADD PRIMARY KEY (Tracking_ID);

ALTER TABLE orders
ADD CONSTRAINT fk_warehouse
FOREIGN KEY (Warehouse_ID)
REFERENCES warehouses(Warehouse_ID);

SHOW CREATE TABLE orders;

SELECT Order_ID, COUNT(*) AS Total_Orders
FROM orders
GROUP BY Order_ID
HAVING COUNT(*) > 1;

SELECT *
FROM routes
WHERE Traffic_Delay_Min IS NULL;

SET SQL_SAFE_UPDATES = 0;

UPDATE routes r
JOIN (
    SELECT Route_ID,
           AVG(Traffic_Delay_Min) AS avg_delay
    FROM routes
    GROUP BY Route_ID
) t
ON r.Route_ID = t.Route_ID
SET r.Traffic_Delay_Min = t.avg_delay
WHERE r.Traffic_Delay_Min IS NULL;

SET SQL_SAFE_UPDATES = 1;

ALTER TABLE orders
MODIFY Order_Date DATE;

ALTER TABLE shipment_tracking
MODIFY Checkpoint_Time DATETIME;

ALTER TABLE orders
MODIFY Order_Date DATE;

SELECT st.Order_ID,
       o.Order_Date,
       st.Checkpoint_Time
FROM shipment_tracking st
JOIN orders o
ON st.Order_ID = o.Order_ID
WHERE st.Checkpoint_Time < o.Order_Date;

SET SQL_SAFE_UPDATES = 0;

UPDATE shipment_tracking st
JOIN orders o
ON st.Order_ID = o.Order_ID
SET st.invalid_date_flag = 1
WHERE st.Checkpoint_Time < o.Order_Date;

SET SQL_SAFE_UPDATES = 1;

SELECT *
FROM shipment_tracking
WHERE invalid_date_flag = 1;

-- Task 2 

-- Task 2.1 Calculate Delivery Delay (Days)

SELECT Order_ID, Checkpoint, Delay_Minutes,
ROUND(Delay_Minutes / 1440, 2) AS delay_days
FROM shipment_tracking;

-- Task 2.2 Top 10 Delayed Routes

SELECT
    Checkpoint,
    AVG(Delay_Minutes) AS avg_delay_minutes,
    ROUND(AVG(Delay_Minutes) / 1440, 2) AS avg_delay_days
FROM shipment_tracking
GROUP BY Checkpoint
ORDER BY avg_delay_minutes DESC
LIMIT 10;

-- Task 2.3 Rank Orders by Delay

SELECT
    Checkpoint,
    Order_ID,
    Delay_Minutes,
    ROUND(Delay_Minutes / 1440, 2) AS delay_days,

    RANK() OVER (
        PARTITION BY Checkpoint
        ORDER BY Delay_Minutes DESC
    ) AS delay_rank

FROM shipment_tracking;

-- Task 3.1 Build Route-Level Dataset

SELECT
    st.Order_ID,

    SUBSTRING_INDEX(
        GROUP_CONCAT(st.Checkpoint ORDER BY st.Checkpoint_Time ASC),
        ',', 1
    ) AS source,

    SUBSTRING_INDEX(
        GROUP_CONCAT(st.Checkpoint ORDER BY st.Checkpoint_Time DESC),
        ',', 1
    ) AS destination,

    MIN(st.Checkpoint_Time) AS start_time,
    MAX(st.Checkpoint_Time) AS end_time,

    SUM(CASE WHEN st.Delay_Reason = 'Traffic' THEN st.Delay_Minutes ELSE 0 END
    ) AS traffic_delay,

    SUM(st.Delay_Minutes) AS total_delay_minutes

FROM shipment_tracking st
GROUP BY st.Order_ID;

-- Task 3.2 Route-Level Aggregation

SELECT
    source,
    destination,

    AVG(DATEDIFF(end_time, start_time)) AS avg_delivery_days,

    AVG(traffic_delay) AS avg_traffic_delay,

    AVG(TIMESTAMPDIFF(MINUTE, start_time, end_time)) AS avg_travel_time_min

FROM (
    SELECT
        st.Order_ID,

        SUBSTRING_INDEX(
            GROUP_CONCAT(st.Checkpoint ORDER BY st.Checkpoint_Time ASC),
            ',', 1
        ) AS source,

        SUBSTRING_INDEX(
            GROUP_CONCAT(st.Checkpoint ORDER BY st.Checkpoint_Time DESC),
            ',', 1
        ) AS destination,

        MIN(st.Checkpoint_Time) AS start_time,
        MAX(st.Checkpoint_Time) AS end_time,

        SUM(
            CASE
                WHEN st.Delay_Reason = 'Traffic'
                THEN st.Delay_Minutes
                ELSE 0
            END
        ) AS traffic_delay

    FROM shipment_tracking st
    GROUP BY st.Order_ID
) route_data

GROUP BY source, destination;

-- Task 3.3 Efficiency Ratio

SELECT
    source,
    destination,

    AVG(TIMESTAMPDIFF(MINUTE, start_time, end_time)) AS avg_time,

    ROUND(
        10000 /
        AVG(TIMESTAMPDIFF(MINUTE, start_time, end_time)),
        2
    ) AS efficiency_ratio

FROM (
    SELECT
        st.Order_ID,

        SUBSTRING_INDEX(
            GROUP_CONCAT(st.Checkpoint ORDER BY st.Checkpoint_Time ASC),
            ',', 1
        ) AS source,

        SUBSTRING_INDEX(
            GROUP_CONCAT(st.Checkpoint ORDER BY st.Checkpoint_Time DESC),
            ',', 1
        ) AS destination,

        MIN(st.Checkpoint_Time) AS start_time,
        MAX(st.Checkpoint_Time) AS end_time

    FROM shipment_tracking st
    GROUP BY st.Order_ID
) t

GROUP BY source, destination
HAVING source != destination;

-- Task 3.4 Worst 3 Routes

SELECT *
FROM (
    SELECT
        source,
        destination,

        AVG(TIMESTAMPDIFF(MINUTE, start_time, end_time)) AS avg_time,

        ROUND(
            10000 /
            AVG(TIMESTAMPDIFF(MINUTE, start_time, end_time)),
            4
        ) AS efficiency_ratio

    FROM (
        SELECT
            st.Order_ID,

            SUBSTRING_INDEX(
                GROUP_CONCAT(st.Checkpoint ORDER BY st.Checkpoint_Time ASC),
                ',', 1
            ) AS source,

            SUBSTRING_INDEX(
                GROUP_CONCAT(st.Checkpoint ORDER BY st.Checkpoint_Time DESC),
                ',', 1
            ) AS destination,

            MIN(st.Checkpoint_Time) AS start_time,
            MAX(st.Checkpoint_Time) AS end_time

        FROM shipment_tracking st
        GROUP BY st.Order_ID
    ) t

    GROUP BY source, destination
    HAVING source != destination
) final

ORDER BY efficiency_ratio ASC
LIMIT 3;

-- Task 3.5 Routes with More Than 20% Delayed Shipments

SELECT
    source,
    destination,

    COUNT(*) AS total_orders,

    SUM(
        CASE
            WHEN total_delay_minutes > 0
            THEN 1
            ELSE 0
        END
    ) AS delayed_orders,

    ROUND(
        SUM(
            CASE
                WHEN total_delay_minutes > 0
                THEN 1
                ELSE 0
            END
        ) * 100.0 / COUNT(*),
        2
    ) AS delay_percentage

FROM (
    SELECT
        st.Order_ID,

        SUBSTRING_INDEX(
            GROUP_CONCAT(st.Checkpoint ORDER BY st.Checkpoint_Time ASC),
            ',', 1
        ) AS source,

        SUBSTRING_INDEX(
            GROUP_CONCAT(st.Checkpoint ORDER BY st.Checkpoint_Time DESC),
            ',', 1
        ) AS destination,

        SUM(st.Delay_Minutes) AS total_delay_minutes

    FROM shipment_tracking st
    GROUP BY st.Order_ID
) t

GROUP BY source, destination

HAVING delay_percentage > 20
AND COUNT(*) >= 2
AND source != destination

ORDER BY delay_percentage DESC;

-- Task 4.1 — Find Top 3 Warehouses with Highest Average Processing Time
SELECT
    Checkpoint AS warehouse,
    AVG(processing_time) AS avg_processing_time

FROM (
    SELECT
        Order_ID,
        Checkpoint,

        TIMESTAMPDIFF(
            MINUTE,
            LAG(Checkpoint_Time) OVER (
                PARTITION BY Order_ID
                ORDER BY Checkpoint_Time
            ),
            Checkpoint_Time
        ) AS processing_time

    FROM shipment_tracking
) t

WHERE processing_time IS NOT NULL

GROUP BY Checkpoint
ORDER BY avg_processing_time DESC
LIMIT 3;

-- Task 4.2 — Total vs Delayed Shipments

SELECT
    Checkpoint AS warehouse,

    COUNT(*) AS total_shipments,

    SUM(
        CASE
            WHEN Delay_Minutes > 0
            THEN 1
            ELSE 0
        END
    ) AS delayed_shipments

FROM shipment_tracking

GROUP BY Checkpoint
ORDER BY delayed_shipments DESC;

-- Task 4.3 — Bottleneck Warehouses Using CTE

WITH processing_data AS (
    SELECT
        Checkpoint,

        TIMESTAMPDIFF(
            MINUTE,
            LAG(Checkpoint_Time) OVER (
                PARTITION BY Order_ID
                ORDER BY Checkpoint_Time
            ),
            Checkpoint_Time
        ) AS processing_time

    FROM shipment_tracking
),

warehouse_avg AS (
    SELECT
        Checkpoint AS warehouse,
        AVG(processing_time) AS avg_processing_time
    FROM processing_data
    WHERE processing_time IS NOT NULL
    GROUP BY Checkpoint
),

global_avg AS (
    SELECT
        AVG(processing_time) AS global_avg_time
    FROM processing_data
    WHERE processing_time IS NOT NULL
)

SELECT
    w.warehouse,
    w.avg_processing_time,
    g.global_avg_time

FROM warehouse_avg w
CROSS JOIN global_avg g

WHERE w.avg_processing_time > g.global_avg_time

ORDER BY w.avg_processing_time DESC;

-- Task 4.4 — Rank Warehouses by On-Time Delivery %

SELECT
    Checkpoint AS warehouse,

    COUNT(*) AS total_shipments,

    SUM(
        CASE
            WHEN Delay_Minutes = 0
            THEN 1
            ELSE 0
        END
    ) AS on_time_shipments,

    ROUND(
        SUM(
            CASE
                WHEN Delay_Minutes = 0
                THEN 1
                ELSE 0
            END
        ) * 100.0 / COUNT(*),
        2
    ) AS on_time_percentage,

    RANK() OVER (
        ORDER BY
        SUM(
            CASE
                WHEN Delay_Minutes = 0
                THEN 1
                ELSE 0
            END
        ) * 1.0 / COUNT(*) DESC
    ) AS warehouse_rank

FROM shipment_tracking
GROUP BY Checkpoint;

-- Task 5.1 — Rank Agents (Per Route) by On-Time Delivery %

SELECT Route_ID, Agent_Name, On_Time_Delivery_Percentage, 
rank() OVER(partition by Route_ID order by On_Time_Delivery_Percentage desc) as agent_rnk
FROM delivery_agents
ORDER BY Route_ID;


-- Task 5.2 — Find Agents with On-Time % < 80%

SELECT Agent_Name, On_Time_Delivery_Percentage,Avg_Speed_KMPH,Experience_Years
FROM delivery_agents
WHERE On_Time_Delivery_Percentage < 80
ORDER BY On_Time_Delivery_Percentage desc;


-- Task 5.3 — Compare Top 5 vs Bottom 5 Agents

WITH agent_performance AS (
    SELECT
        Agent_ID,
        Route_ID,

        ROUND(
            SUM(
                CASE
                    WHEN Actual_Delivery_Date <= Expected_Delivery_Date
                    THEN 1
                    ELSE 0
                END
            ) * 100.0 / COUNT(Order_ID),
            2
        ) AS on_time_pct,

        AVG(DATEDIFF(Actual_Delivery_Date, Order_Date)) AS avg_days

    FROM orders
    GROUP BY Agent_ID, Route_ID
),

ranked AS (
    SELECT *,
           RANK() OVER (ORDER BY on_time_pct DESC) AS top_rank,
           RANK() OVER (ORDER BY on_time_pct ASC) AS bottom_rank
    FROM agent_performance
)

SELECT 'Top 5' AS category,
       ROUND(AVG(avg_days),2) AS avg_delivery_days
FROM ranked
WHERE top_rank <= 5

UNION ALL

SELECT 'Bottom 5',
       ROUND(AVG(avg_days),2)
FROM ranked
WHERE bottom_rank <= 5;

-- Task 6: Shipment Tracking Analytics

-- Task 6.1 — For Each Order, List the Last Checkpoint and Time

SELECT
    Order_ID,
    Checkpoint,
    Checkpoint_Time
FROM (
    SELECT *,
           ROW_NUMBER() OVER (
               PARTITION BY Order_ID
               ORDER BY Checkpoint_Time DESC
           ) AS rn
    FROM shipment_tracking
) t
WHERE rn = 1;

-- Task 6.2 — Most Common Delay Reasons

SELECT
    Delay_Reason,
    COUNT(*) AS total_occurrences
FROM shipment_tracking
WHERE Delay_Reason != 'None'
GROUP BY Delay_Reason
ORDER BY total_occurrences DESC;

-- Task 6.3 — Orders with More Than 2 Delayed Checkpoints

SELECT
    Order_ID,
    COUNT(*) AS delay_count
FROM shipment_tracking
WHERE Delay_Minutes > 0
AND invalid_date_flag = 0
GROUP BY Order_ID
HAVING COUNT(*) > 2
ORDER BY delay_count DESC;



-- Task 7: Advanced KPI Reporting

-- Task 7.1 — Average Delivery Delay per Region (Start_Location)

SELECT
    r.Start_Location,
    ROUND(
        AVG(
            DATEDIFF(
                o.Actual_Delivery_Date,
                o.Expected_Delivery_Date
            )
        ),
        2
    ) AS avg_delay_days

FROM orders o
JOIN routes r
ON o.Route_ID = r.Route_ID

GROUP BY r.Start_Location
ORDER BY avg_delay_days DESC;

-- Task 7.2 — On-Time Delivery Percentage

SELECT
    ROUND(
        SUM(
            CASE
                WHEN Actual_Delivery_Date <= Expected_Delivery_Date
                THEN 1
                ELSE 0
            END
        ) * 100.0 / COUNT(*),
        2
    ) AS on_time_delivery_pct

FROM orders;

-- Task 7.3 — Average Traffic Delay per Route

SELECT
    o.Route_ID,

    ROUND(
        AVG(st.Delay_Minutes),
        2
    ) AS avg_traffic_delay

FROM shipment_tracking st
JOIN orders o
ON st.Order_ID = o.Order_ID

WHERE st.Delay_Reason = 'Traffic'

GROUP BY o.Route_ID
ORDER BY avg_traffic_delay DESC;









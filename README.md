# Flipkart Logistics Optimization – SQL Analytics Project

## Project Overview
This project focuses on analyzing Flipkart's logistics and delivery operations using MySQL. The objective is to identify delivery delays, evaluate route efficiency, analyze warehouse performance, measure delivery agent performance, and monitor shipment tracking.

SQL queries are used to transform logistics data into meaningful insights that can help improve delivery operations and supply chain efficiency.

## Project Objectives
- Analyze delivery delays and shipment performance.
- Identify routes with high traffic delays.
- Evaluate warehouse processing time and operational bottlenecks.
- Analyze delivery agent performance.
- Track shipment checkpoints and delay reasons.
- Develop logistics KPIs to support data-driven decisions.

## Tools & Technologies
- MySQL
- SQL
- Joins
- Common Table Expressions (CTEs)
- Subqueries
- Window Functions
- Aggregate Functions
- Data Cleaning and Preprocessing

## Database Overview
The project uses the following tables:

- **Orders:** Contains order details, dates, delivery information, and related IDs.
- **Routes:** Contains route details, locations, and traffic delay information.
- **Warehouses:** Contains warehouse information.
- **Delivery Agents:** Contains agent details, experience, speed, and delivery performance.
- **Shipment Tracking:** Contains shipment checkpoints, timestamps, delay minutes, and delay reasons.

## Project Workflow

### 1. Data Cleaning and Preprocessing
- Checked for duplicate records.
- Verified primary and foreign key relationships.
- Modified column data types.
- Handled missing traffic delay values.
- Identified invalid shipment checkpoint dates.

### 2. Delivery Delay Analysis
- Calculated delivery delays in days and minutes.
- Identified the top 10 delayed checkpoints.
- Ranked orders based on delivery delays.
- Analyzed shipment delay patterns.

### 3. Route Optimization Analysis
- Created route-level datasets using shipment checkpoints.
- Calculated average delivery time and traffic delays.
- Developed route efficiency metrics.
- Identified the three least efficient routes.
- Identified routes with more than 20% delayed shipments.

### 4. Warehouse Performance Analysis
- Identified warehouses with the highest average processing time.
- Compared total and delayed shipments.
- Used CTEs to identify warehouse bottlenecks.
- Ranked warehouses based on on-time delivery percentage.

### 5. Delivery Agent Performance
- Ranked delivery agents by on-time delivery percentage for each route.
- Identified agents with less than 80% on-time delivery.
- Compared the performance of top and bottom delivery agents.
- Suggested training and workload-balancing strategies.

### 6. Shipment Tracking Analytics
- Identified the latest checkpoint for each order.
- Analyzed the most common shipment delay reasons.
- Identified orders with more than two delayed checkpoints.

### 7. Advanced KPI Reporting
- Calculated average delivery delays by region.
- Measured overall on-time delivery percentage.
- Analyzed average traffic delays across routes.

## Key Findings

- Overall on-time delivery percentage was **72.67%**.
- Route RT_11 recorded the highest average traffic delay of **82.70 minutes**.
- RT_04 and RT_16 were also identified as high-traffic-delay routes.
- Traffic was the most common delay reason, with **387 occurrences**.
- Weather caused 192 delay occurrences, while technical issues accounted for 107.
- Hub_1_Mumbai, Hub_1_Ahmedabad, and Hub_3_Mumbai recorded the highest average processing times.
- Ahmedabad recorded the highest average regional delivery delay of **0.61 days**.
- The top five delivery agents completed deliveries in an average of **4.10 days**, compared with **5.62 days** for the bottom five.

## Business Recommendations

- Optimize routes with high traffic-related delays.
- Improve warehouse processing efficiency at bottleneck locations.
- Provide additional training and mentorship to low-performing delivery agents.
- Balance delivery workloads across agents.
- Monitor logistics KPIs regularly.
- Use real-time tracking and route optimization tools to improve delivery efficiency.

## Project Files

- `flipkart - sql project.sql` – SQL queries covering data cleaning, delivery analysis, route optimization, warehouse performance, agent performance, and shipment tracking.
- `SQL - Intershala.pptx` – Project presentation containing analysis, insights, and recommendations.

## How to Run the Project

1. Download or clone this repository.
2. Open MySQL Workbench.
3. Import the required project datasets into MySQL.
4. Open the SQL script.
5. Execute the queries section by section.
6. Review the results to understand logistics performance and operational bottlenecks.

**Note:** The SQL script expects the project tables and datasets to be available in the MySQL database.

## Author
Nikhil Kumar Shukla

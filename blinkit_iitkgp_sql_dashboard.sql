-- Blinkit @ IIT Kharagpur: SQL dashboard foundation
-- Source: Product Requirements Document (PRD), Version 1.0.
-- Dialect: SQLite 3
--
-- IMPORTANT:
-- The PRD contains proposed pilot targets and illustrative assumptions,
-- not observed operating performance. This script preserves them as targets/
-- assumptions. Actual-performance tables are intentionally empty.

PRAGMA foreign_keys = ON;

DROP VIEW IF EXISTS vw_unit_economics_dashboard;
DROP VIEW IF EXISTS vw_guardrail_dashboard;
DROP VIEW IF EXISTS vw_success_metrics_dashboard;
DROP VIEW IF EXISTS vw_okr_dashboard;
DROP TABLE IF EXISTS actual_metric_observations;
DROP TABLE IF EXISTS event_dictionary;
DROP TABLE IF EXISTS project_timeline;
DROP TABLE IF EXISTS unit_economics_assumptions;
DROP TABLE IF EXISTS guardrail_metrics;
DROP TABLE IF EXISTS success_metrics;
DROP TABLE IF EXISTS pilot_okr_targets;
DROP TABLE IF EXISTS project_info;

CREATE TABLE project_info (
    project_id INTEGER PRIMARY KEY,
    project_name TEXT NOT NULL,
    product_category TEXT,
    product_type TEXT,
    proposed_market TEXT,
    prd_version TEXT,
    prd_date TEXT,
    document_status TEXT
);

INSERT INTO project_info VALUES
(1, 'Blinkit @ IIT Kharagpur',
 'Quick Commerce / Hyperlocal Delivery',
 'Campus-specific service expansion',
 'IIT Kharagpur Campus, West Bengal',
 '1.0', '12 December 2026', 'Proposed – For review');

-- OKR targets (kept separate from the success-metric table because
-- the PRD lists average customer rating as 4.3/5 here).
CREATE TABLE pilot_okr_targets (
    target_id INTEGER PRIMARY KEY,
    key_result TEXT NOT NULL,
    proposed_target_value REAL NOT NULL,
    unit TEXT
);

INSERT INTO pilot_okr_targets VALUES
(1, 'Register initial campus users', 1000, 'users'),
(2, 'Monthly active users', 600, 'users'),
(3, 'Successful orders', 2000, 'orders per month'),
(4, 'Repeat purchase rate', 35, 'percent'),
(5, 'Successful delivery rate', 95, 'percent'),
(6, 'Average customer rating', 4.3, 'out of 5');

-- Success metrics (PRD Section 3.2; values retained as written).
CREATE TABLE success_metrics (
    metric_id INTEGER PRIMARY KEY,
    metric_name TEXT NOT NULL,
    metric_definition TEXT,
    proposed_target_value REAL NOT NULL,
    unit TEXT
);

INSERT INTO success_metrics VALUES
(1, 'Customer acquisition', 'New registered campus users', 1000, 'users'),
(2, 'Monthly active users', 'Unique active customers per month', 600, 'users'),
(3, 'Conversion rate', 'Orders placed / eligible product-viewing users', 15, 'percent'),
(4, 'Average order value', 'Average value per completed order', 250, 'INR'),
(5, 'Order frequency', 'Average orders per active user per month', 3, 'orders/user/month'),
(6, 'Repeat purchase rate', 'Customers placing another order', 35, 'percent'),
(7, 'On-time delivery', 'Orders delivered within promised ETA', 90, 'percent'),
(8, 'Order fulfilment rate', 'Successfully fulfilled orders', 95, 'percent'),
(9, 'Customer rating', 'Average customer rating', 4.2, 'out of 5');

CREATE TABLE guardrail_metrics (
    guardrail_id INTEGER PRIMARY KEY,
    guardrail_metric TEXT NOT NULL,
    proposed_threshold_or_rule TEXT NOT NULL,
    numeric_threshold REAL,
    comparison TEXT,
    unit TEXT
);

INSERT INTO guardrail_metrics VALUES
(1, 'Order cancellation rate', 'Below 5%', 5, '<', 'percent'),
(2, 'Product unavailability', 'Below 8%', 8, '<', 'percent'),
(3, 'Customer complaints', 'Below 3% of orders', 3, '<', 'percent of orders'),
(4, 'Refund rate', 'Below 3%', 3, '<', 'percent'),
(5, 'Delivery partner safety', 'Zero tolerance for unsafe practices', 0, '=', 'zero tolerance'),
(6, 'Delivery cost', 'Within approved unit economics', NULL, NULL, 'rule'),
(7, 'Campus security violations', 'Zero', 0, '=', 'incidents');

-- Illustrative unit-economics inputs (not actual revenue/profit).
CREATE TABLE unit_economics_assumptions (
    assumption_id INTEGER PRIMARY KEY,
    assumption_name TEXT NOT NULL,
    value REAL NOT NULL,
    unit TEXT,
    note TEXT
);

INSERT INTO unit_economics_assumptions VALUES
(1, 'Average order value', 250, 'INR/order', 'Illustrative input'),
(2, 'Orders per day', 100, 'orders/day', 'Illustrative input'),
(3, 'Daily GMV', 25000, 'INR/day', 'Illustrative input stated in PRD'),
(4, 'Monthly GMV (30 days)', 750000, 'INR/month', 'Illustrative input stated in PRD');

CREATE TABLE event_dictionary (
    event_id INTEGER PRIMARY KEY,
    event_name TEXT NOT NULL UNIQUE,
    trigger_description TEXT,
    purpose TEXT
);

INSERT INTO event_dictionary VALUES
(1, 'Campus_Location_Selected', 'User selects campus', 'Measure campus adoption'),
(2, 'Hostel_Selected', 'User selects a delivery point', 'Understand demand by location'),
(3, 'Product_Viewed', 'User views a product', 'Understand product interest'),
(4, 'Add_To_Cart', 'Product added to cart', 'Measure purchase intent'),
(5, 'Checkout_Started', 'Checkout initiated', 'Measure funnel progression'),
(6, 'Order_Placed', 'Order confirmed', 'Measure demand'),
(7, 'Payment_Success', 'Payment completed', 'Track payment performance'),
(8, 'Order_Delivered', 'Order completed', 'Measure fulfilment'),
(9, 'Order_Cancelled', 'Order cancelled', 'Identify operational problems'),
(10, 'Feedback_Submitted', 'Rating submitted', 'Measure customer satisfaction');

CREATE TABLE project_timeline (
    timeline_id INTEGER PRIMARY KEY,
    task TEXT NOT NULL,
    planned_timeline TEXT NOT NULL,
    start_week INTEGER,
    end_week INTEGER
);

INSERT INTO project_timeline VALUES
(1, 'Leadership approval', 'Week 1', 1, 1),
(2, 'Campus feasibility study', 'Weeks 1–2', 1, 2),
(3, 'Student research', 'Week 2', 2, 2),
(4, 'Business model finalisation', 'Week 3', 3, 3),
(5, 'PRD finalisation', 'Week 3', 3, 3),
(6, 'UI/UX design', 'Week 4', 4, 4),
(7, 'Prototype testing', 'Week 5', 5, 5),
(8, 'Technical development', 'Weeks 6–8', 6, 8),
(9, 'Operational setup', 'Weeks 7–9', 7, 9),
(10, 'Internal testing', 'Week 9', 9, 9),
(11, 'Beta launch', 'Week 10', 10, 10),
(12, 'Pilot evaluation', 'Week 11', 11, 11),
(13, 'Final improvements', 'Week 12', 12, 12);

-- Empty fact table: populate only with measured pilot results.
CREATE TABLE actual_metric_observations (
    observation_id INTEGER PRIMARY KEY,
    metric_name TEXT NOT NULL,
    actual_value REAL NOT NULL,
    observation_date TEXT NOT NULL,
    note TEXT
);

-- Dashboard views
CREATE VIEW vw_okr_dashboard AS
SELECT
    key_result,
    proposed_target_value,
    unit,
    'PROPOSED PILOT TARGET — NOT ACTUAL PERFORMANCE' AS data_status
FROM pilot_okr_targets;

CREATE VIEW vw_success_metrics_dashboard AS
SELECT
    metric_name,
    metric_definition,
    proposed_target_value,
    unit,
    'TARGET ONLY — actual value not supplied in PRD' AS data_status
FROM success_metrics;

CREATE VIEW vw_guardrail_dashboard AS
SELECT
    guardrail_metric,
    proposed_threshold_or_rule,
    numeric_threshold,
    comparison,
    unit,
    'PROPOSED GUARDRAIL' AS data_status
FROM guardrail_metrics;

CREATE VIEW vw_unit_economics_dashboard AS
SELECT
    assumption_name,
    value,
    unit,
    note,
    'ILLUSTRATIVE ASSUMPTION — NOT ACTUAL GMV/REVENUE/PROFIT' AS data_status
FROM unit_economics_assumptions;

-- Useful starter queries:
-- SELECT * FROM vw_okr_dashboard;
-- SELECT * FROM vw_success_metrics_dashboard;
-- SELECT * FROM vw_guardrail_dashboard;
-- SELECT * FROM vw_unit_economics_dashboard;
-- SELECT * FROM event_dictionary ORDER BY event_id;
-- SELECT * FROM project_timeline ORDER BY timeline_id;
-- SELECT * FROM actual_metric_observations;

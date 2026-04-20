-- =========================
-- TENANTS
-- =========================
CREATE TABLE tenants (
    tenant_id INT IDENTITY(1,1) PRIMARY KEY,
    name NVARCHAR(255) NOT NULL,
    created_at DATETIME DEFAULT GETDATE()
);

-- =========================
-- USERS
-- =========================
CREATE TABLE users (
    user_id INT IDENTITY(1,1) PRIMARY KEY,
    tenant_id INT NOT NULL,
    name NVARCHAR(255) NOT NULL,
    email NVARCHAR(255) UNIQUE NOT NULL,
    is_deleted BIT DEFAULT 0,
    created_at DATETIME DEFAULT GETDATE(),
    FOREIGN KEY (tenant_id) REFERENCES tenants(tenant_id)
);

-- =========================
-- PLANS
-- =========================
CREATE TABLE plans (
    plan_id INT IDENTITY(1,1) PRIMARY KEY,
    name NVARCHAR(100) NOT NULL,
    base_price DECIMAL(10,2) NOT NULL,
    included_api_calls INT NOT NULL,
    included_storage_gb INT NOT NULL,
    overage_cost_per_api DECIMAL(10,4),
    overage_cost_per_gb DECIMAL(10,4),
    created_at DATETIME DEFAULT GETDATE()
);

-- =========================
-- SUBSCRIPTIONS
-- =========================
CREATE TABLE subscriptions (
    subscription_id INT IDENTITY(1,1) PRIMARY KEY,
    tenant_id INT NOT NULL,
    plan_id INT NOT NULL,
    billing_cycle NVARCHAR(10) CHECK (billing_cycle IN ('MONTHLY', 'YEARLY')),
    start_date DATE NOT NULL,
    end_date DATE,
    status NVARCHAR(20) CHECK (status IN ('ACTIVE', 'CANCELLED', 'EXPIRED')),
    created_at DATETIME DEFAULT GETDATE(),
    FOREIGN KEY (tenant_id) REFERENCES tenants(tenant_id),
    FOREIGN KEY (plan_id) REFERENCES plans(plan_id)
);

-- =========================
-- SUBSCRIPTION HISTORY
-- =========================
CREATE TABLE subscription_history (
    history_id INT IDENTITY(1,1) PRIMARY KEY,
    subscription_id INT,
    plan_id INT,
    base_price DECIMAL(10,2),
    billing_cycle NVARCHAR(10),
    start_date DATE,
    end_date DATE,
    changed_at DATETIME DEFAULT GETDATE(),
    FOREIGN KEY (subscription_id) REFERENCES subscriptions(subscription_id)
);

-- =========================
-- ACTIONS
-- =========================
CREATE TABLE actions (
    action_id INT IDENTITY(1,1) PRIMARY KEY,
    action_type NVARCHAR(50) NOT NULL,
    unit_cost INT DEFAULT 1
);

-- =========================
-- BILLING PERIODS
-- =========================
CREATE TABLE billing_periods (
    period_id INT IDENTITY(1,1) PRIMARY KEY,
    tenant_id INT,
    subscription_id INT,
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    FOREIGN KEY (tenant_id) REFERENCES tenants(tenant_id),
    FOREIGN KEY (subscription_id) REFERENCES subscriptions(subscription_id)
);

-- =========================
-- USAGE LOG
-- =========================
CREATE TABLE usage_log (
    usage_id INT IDENTITY(1,1) PRIMARY KEY,
    tenant_id INT,
    user_id INT,
    action_id INT,
    usage_units INT NOT NULL,
    usage_date DATE NOT NULL,
    billing_period_start DATE NOT NULL,
    billing_period_end DATE NOT NULL,
    FOREIGN KEY (tenant_id) REFERENCES tenants(tenant_id),
    FOREIGN KEY (user_id) REFERENCES users(user_id),
    FOREIGN KEY (action_id) REFERENCES actions(action_id),
    CHECK (billing_period_start <= usage_date AND billing_period_end >= usage_date)
);

-- =========================
-- INVOICES
-- =========================
CREATE TABLE invoices (
    invoice_id INT IDENTITY(1,1) PRIMARY KEY,
    tenant_id INT,
    billing_period_start DATE,
    billing_period_end DATE,
    total_amount DECIMAL(12,2),
    status NVARCHAR(20) CHECK (status IN ('PENDING', 'PAID', 'OVERDUE')),
    created_at DATETIME DEFAULT GETDATE(),
    FOREIGN KEY (tenant_id) REFERENCES tenants(tenant_id)
);

-- =========================
-- INVOICE LINE ITEMS
-- =========================
CREATE TABLE invoice_line_items (
    line_item_id INT IDENTITY(1,1) PRIMARY KEY,
    invoice_id INT,
    description NVARCHAR(255),
    amount DECIMAL(12,2),
    FOREIGN KEY (invoice_id) REFERENCES invoices(invoice_id)
);

-- =========================
-- AUDIT LOG
-- =========================
CREATE TABLE audit_log (
    audit_id INT IDENTITY(1,1) PRIMARY KEY,
    table_name NVARCHAR(100),
    record_id INT,
    operation NVARCHAR(10) CHECK (operation IN ('INSERT', 'UPDATE', 'DELETE')),
    old_value NVARCHAR(MAX),
    new_value NVARCHAR(MAX),
    changed_by NVARCHAR(100),
    changed_at DATETIME DEFAULT GETDATE()
);

-- =========================
-- INDEXES
-- =========================
CREATE INDEX idx_usage_tenant_date 
ON usage_log(tenant_id, usage_date);

CREATE INDEX idx_subscription_tenant 
ON subscriptions(tenant_id);

CREATE INDEX idx_invoice_tenant 
ON invoices(tenant_id);

CREATE INDEX idx_users_tenant 
ON users(tenant_id);


-- =========================
-- TENANTS (5)
-- =========================
INSERT INTO tenants (name) VALUES
('Alpha Corp'),
('Beta Ltd'),
('Gamma Inc'),
('Delta Solutions'),
('Epsilon Tech');

-- =========================
-- PLANS
-- =========================
INSERT INTO plans (name, base_price, included_api_calls, included_storage_gb, overage_cost_per_api, overage_cost_per_gb)
VALUES
('Basic', 100, 1000, 50, 0.05, 1),
('Pro', 300, 5000, 200, 0.04, 0.8),
('Enterprise', 1000, 20000, 1000, 0.02, 0.5);

-- =========================
-- ACTIONS
-- =========================
INSERT INTO actions (action_type, unit_cost) VALUES
('API_CALL', 1),
('EXPORT', 5),
('UPLOAD', 2),
('REPORT', 3);

-- =========================
-- USERS (5–10 per tenant)
-- =========================
INSERT INTO users (tenant_id, name, email) VALUES
-- Tenant 1
(1,'A_User1','a1@mail.com'),
(1,'A_User2','a2@mail.com'),
(1,'A_User3','a3@mail.com'),
(1,'A_User4','a4@mail.com'),
(1,'A_User5','a5@mail.com'),

-- Tenant 2
(2,'B_User1','b1@mail.com'),
(2,'B_User2','b2@mail.com'),
(2,'B_User3','b3@mail.com'),
(2,'B_User4','b4@mail.com'),
(2,'B_User5','b5@mail.com'),

-- Tenant 3
(3,'C_User1','c1@mail.com'),
(3,'C_User2','c2@mail.com'),
(3,'C_User3','c3@mail.com'),
(3,'C_User4','c4@mail.com'),
(3,'C_User5','c5@mail.com'),

-- Tenant 4
(4,'D_User1','d1@mail.com'),
(4,'D_User2','d2@mail.com'),
(4,'D_User3','d3@mail.com'),
(4,'D_User4','d4@mail.com'),
(4,'D_User5','d5@mail.com'),

-- Tenant 5
(5,'E_User1','e1@mail.com'),
(5,'E_User2','e2@mail.com'),
(5,'E_User3','e3@mail.com'),
(5,'E_User4','e4@mail.com'),
(5,'E_User5','e5@mail.com');

-- =========================
-- SUBSCRIPTIONS (2–3 per tenant)
-- =========================
INSERT INTO subscriptions (tenant_id, plan_id, billing_cycle, start_date, end_date, status) VALUES
-- Tenant 1
(1,1,'MONTHLY','2025-01-01','2025-02-15','EXPIRED'),
(1,2,'MONTHLY','2025-02-16',NULL,'ACTIVE'),

-- Tenant 2
(2,1,'MONTHLY','2025-01-01','2025-03-01','EXPIRED'),
(2,3,'MONTHLY','2025-03-02',NULL,'ACTIVE'),

-- Tenant 3
(3,2,'YEARLY','2025-01-01',NULL,'ACTIVE'),

-- Tenant 4
(4,1,'MONTHLY','2025-01-01','2025-02-01','EXPIRED'),
(4,2,'MONTHLY','2025-02-02','2025-03-01','EXPIRED'),
(4,3,'MONTHLY','2025-03-02',NULL,'ACTIVE'),

-- Tenant 5
(5,2,'MONTHLY','2025-01-01',NULL,'ACTIVE');

-- =========================
-- SUBSCRIPTION HISTORY
-- =========================
INSERT INTO subscription_history (subscription_id, plan_id, base_price, billing_cycle, start_date, end_date)
SELECT subscription_id, plan_id, 
       (SELECT base_price FROM plans p WHERE p.plan_id = s.plan_id),
       billing_cycle, start_date, end_date
FROM subscriptions s;

-- =========================
-- BILLING PERIODS (Jan–Mar)
-- =========================
INSERT INTO billing_periods (tenant_id, subscription_id, start_date, end_date)
VALUES
(1,1,'2025-01-01','2025-01-31'),
(1,2,'2025-02-01','2025-02-28'),
(1,2,'2025-03-01','2025-03-31'),

(2,3,'2025-01-01','2025-01-31'),
(2,3,'2025-02-01','2025-02-28'),
(2,4,'2025-03-01','2025-03-31'),

(3,5,'2025-01-01','2025-03-31'),

(4,6,'2025-01-01','2025-01-31'),
(4,7,'2025-02-01','2025-02-28'),
(4,8,'2025-03-01','2025-03-31'),

(5,9,'2025-01-01','2025-01-31'),
(5,9,'2025-02-01','2025-02-28'),
(5,9,'2025-03-01','2025-03-31');

-- =========================
-- USAGE LOG (sample realistic spread)
-- =========================
INSERT INTO usage_log (tenant_id, user_id, action_id, usage_units, usage_date, billing_period_start, billing_period_end)
VALUES
-- Tenant 1 (heavy usage)
(1,1,1,1200,'2025-01-10','2025-01-01','2025-01-31'),
(1,2,2,200,'2025-02-10','2025-02-01','2025-02-28'),
(1,3,1,6000,'2025-03-15','2025-03-01','2025-03-31'),

-- Tenant 2
(2,6,1,800,'2025-01-12','2025-01-01','2025-01-31'),
(2,7,3,300,'2025-02-18','2025-02-01','2025-02-28'),
(2,8,1,25000,'2025-03-10','2025-03-01','2025-03-31'),

-- Tenant 3
(3,11,1,10000,'2025-02-10','2025-01-01','2025-03-31'),

-- Tenant 4
(4,16,1,900,'2025-01-05','2025-01-01','2025-01-31'),
(4,17,2,400,'2025-02-10','2025-02-01','2025-02-28'),
(4,18,1,22000,'2025-03-20','2025-03-01','2025-03-31'),

-- Tenant 5
(5,21,1,4000,'2025-01-15','2025-01-01','2025-01-31'),
(5,22,3,500,'2025-02-14','2025-02-01','2025-02-28'),
(5,23,1,6000,'2025-03-25','2025-03-01','2025-03-31');

-- =========================
-- INVOICES
-- =========================
INSERT INTO invoices (tenant_id, billing_period_start, billing_period_end, total_amount, status)
VALUES
(1,'2025-01-01','2025-01-31',150,'PAID'),
(1,'2025-02-01','2025-02-28',350,'PAID'),
(1,'2025-03-01','2025-03-31',800,'PENDING');

-- =========================
-- INVOICE LINE ITEMS
-- =========================
INSERT INTO invoice_line_items (invoice_id, description, amount)
VALUES
(1,'Base Plan',100),
(1,'Overage',50),
(2,'Base Plan',300),
(2,'Overage',50),
(3,'Base Plan',300),
(3,'Overage',500);

SELECT 
    u.tenant_id,
    YEAR(u.usage_date) AS yr,
    MONTH(u.usage_date) AS mn,

    p.base_price,
    p.included_api_calls,

    SUM(u.usage_units) AS total_usage,

    CASE 
        WHEN SUM(u.usage_units) > p.included_api_calls
        THEN SUM(u.usage_units) - p.included_api_calls
        ELSE 0
    END AS overage_units,

    CASE 
        WHEN SUM(u.usage_units) > p.included_api_calls
        THEN p.base_price + 
             (SUM(u.usage_units) - p.included_api_calls) * p.overage_cost_per_api
        ELSE p.base_price
    END AS total_bill

FROM usage_log u
JOIN subscriptions s 
    ON u.tenant_id = s.tenant_id
    AND u.usage_date BETWEEN s.start_date AND ISNULL(s.end_date, GETDATE())
JOIN plans p 
    ON s.plan_id = p.plan_id

GROUP BY 
    u.tenant_id,
    YEAR(u.usage_date),
    MONTH(u.usage_date),
    p.base_price,
    p.included_api_calls,
    p.overage_cost_per_api

ORDER BY u.tenant_id, yr, mn;

-- Q2: Overuse Detection
-- Find tenants who exceeded 150% of included limits for 3 consecutive months

SELECT tenant_id
FROM (
    SELECT 
        u.tenant_id,
        YEAR(u.usage_date) AS yr,
        MONTH(u.usage_date) AS mn
    FROM usage_log u
    JOIN subscriptions s 
        ON u.tenant_id = s.tenant_id
        AND u.usage_date BETWEEN s.start_date AND ISNULL(s.end_date, GETDATE())
    JOIN plans p 
        ON s.plan_id = p.plan_id
    GROUP BY 
        u.tenant_id,
        YEAR(u.usage_date),
        MONTH(u.usage_date),
        p.included_api_calls
    HAVING SUM(u.usage_units) > 1.5 * p.included_api_calls
) t
GROUP BY tenant_id
HAVING COUNT(*) >= 3;

-- Q3: Top 3 users causing highest usage per tenant

SELECT 
    tenant_id,
    user_id,
    total_usage,

    ROUND(
        total_usage * 100.0 / 
        SUM(total_usage) OVER (PARTITION BY tenant_id),
        2
    ) AS percentage

FROM (
    SELECT 
        tenant_id,
        user_id,
        SUM(usage_units) AS total_usage,
        ROW_NUMBER() OVER (
            PARTITION BY tenant_id 
            ORDER BY SUM(usage_units) DESC
        ) AS rank_no
    FROM usage_log
    GROUP BY tenant_id, user_id
) t

WHERE rank_no <= 3;
-- Q4: Churn Risk Report
-- Find tenants who:
-- 1. Reduced user count by >30%
-- 2. Increased usage
-- 3. Last 2 months

DECLARE @max_date DATE = (SELECT MAX(usage_date) FROM usage_log);

SELECT tenant_id
FROM usage_log
GROUP BY tenant_id
HAVING 
    (
        COUNT(DISTINCT CASE 
            WHEN MONTH(usage_date)=MONTH(DATEADD(MONTH,-1,@max_date)) 
            THEN user_id END)
        -
        COUNT(DISTINCT CASE 
            WHEN MONTH(usage_date)=MONTH(@max_date) 
            THEN user_id END)
    )
    >
    COUNT(DISTINCT CASE 
        WHEN MONTH(usage_date)=MONTH(DATEADD(MONTH,-1,@max_date)) 
        THEN user_id END) * 0.3

    AND

    SUM(CASE 
        WHEN MONTH(usage_date)=MONTH(@max_date) 
        THEN usage_units ELSE 0 END)
    >
    SUM(CASE 
        WHEN MONTH(usage_date)=MONTH(DATEADD(MONTH,-1,@max_date)) 
        THEN usage_units ELSE 0 END);

-- Q5: Audit Reconstruction
-- Get subscription details of a tenant at a given past date

DECLARE @tenant_id INT = 1;
DECLARE @check_date DATE = '2025-02-10';

SELECT 
    s.subscription_id,
    s.tenant_id,
    s.plan_id,
    sh.base_price,
    sh.billing_cycle,
    sh.start_date,
    sh.end_date

FROM subscription_history sh
JOIN subscriptions s 
    ON sh.subscription_id = s.subscription_id

WHERE 
    s.tenant_id = @tenant_id
    AND @check_date BETWEEN sh.start_date AND ISNULL(sh.end_date, GETDATE());

	-- Reduce active users for Tenant 1 (simulate churn)
UPDATE users 
SET is_deleted = 1
WHERE tenant_id = 1 AND user_id IN (1,2);

-- Increase usage in March for Tenant 1
INSERT INTO usage_log (tenant_id, user_id, action_id, usage_units, usage_date, billing_period_start, billing_period_end)
VALUES
(1,3,1,5000,'2025-03-10','2025-03-01','2025-03-31');

-- Reset tenant 1 usage for clean test
DELETE FROM usage_log WHERE tenant_id = 1;

-- FEB: More users, lower usage
INSERT INTO usage_log VALUES
(1,1,1,500,'2025-02-10','2025-02-01','2025-02-28'),
(1,2,1,500,'2025-02-12','2025-02-01','2025-02-28'),
(1,3,1,500,'2025-02-15','2025-02-01','2025-02-28'),
(1,4,1,500,'2025-02-18','2025-02-01','2025-02-28');

-- MAR: Fewer users, higher usage
INSERT INTO usage_log VALUES
(1,1,1,3000,'2025-03-10','2025-03-01','2025-03-31'),
(1,2,1,3000,'2025-03-12','2025-03-01','2025-03-31');

-- Speed up subscription lookup
CREATE INDEX idx_subscription_tenant_dates 
ON subscriptions(tenant_id, start_date, end_date);

CREATE VIEW monthly_usage_summary AS
SELECT 
    tenant_id,
    YEAR(usage_date) AS yr,
    MONTH(usage_date) AS mn,
    SUM(usage_units) AS total_usage
FROM usage_log
GROUP BY tenant_id, YEAR(usage_date), MONTH(usage_date);

--PART 5

-- Trigger: Prevent usage if subscription is not active

ALTER TRIGGER trg_check_active_subscription
ON usage_log
INSTEAD OF INSERT
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1
        FROM inserted i
        LEFT JOIN subscriptions s 
            ON i.tenant_id = s.tenant_id
            AND i.usage_date BETWEEN s.start_date AND ISNULL(s.end_date, GETDATE())
        WHERE s.subscription_id IS NULL
    )
    BEGIN
        THROW 50000, 'Subscription not active. Insert blocked.', 1;
    END

    -- Insert only if valid
    INSERT INTO usage_log (
        tenant_id,
        user_id,
        action_id,
        usage_units,
        usage_date,
        billing_period_start,
        billing_period_end
    )
    SELECT 
        tenant_id,
        user_id,
        action_id,
        usage_units,
        usage_date,
        billing_period_start,
        billing_period_end
    FROM inserted;
END

INSERT INTO usage_log VALUES (99,1,1,100,'2025-03-10','2025-03-01','2025-03-31');
-- Trigger: Audit updates on subscriptions

CREATE OR ALTER TRIGGER trg_audit_subscriptions
ON subscriptions
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;

    -- INSERT
    INSERT INTO audit_log
    SELECT 
        'subscriptions',
        i.subscription_id,
        'INSERT',
        NULL,
        (SELECT * FROM inserted i2 WHERE i2.subscription_id = i.subscription_id FOR JSON AUTO),
        SYSTEM_USER,
        GETDATE()
    FROM inserted i
    WHERE NOT EXISTS (
        SELECT 1 FROM deleted d WHERE d.subscription_id = i.subscription_id
    );

    -- DELETE
    INSERT INTO audit_log
    SELECT 
        'subscriptions',
        d.subscription_id,
        'DELETE',
        (SELECT * FROM deleted d2 WHERE d2.subscription_id = d.subscription_id FOR JSON AUTO),
        NULL,
        SYSTEM_USER,
        GETDATE()
    FROM deleted d
    WHERE NOT EXISTS (
        SELECT 1 FROM inserted i WHERE i.subscription_id = d.subscription_id
    );

    -- UPDATE
    INSERT INTO audit_log
    SELECT 
        'subscriptions',
        i.subscription_id,
        'UPDATE',
        (SELECT * FROM deleted d2 WHERE d2.subscription_id = i.subscription_id FOR JSON AUTO),
        (SELECT * FROM inserted i2 WHERE i2.subscription_id = i.subscription_id FOR JSON AUTO),
        SYSTEM_USER,
        GETDATE()
    FROM inserted i
    JOIN deleted d ON i.subscription_id = d.subscription_id;
END;
select * from audit_log


INSERT INTO subscriptions (tenant_id, plan_id, billing_cycle, start_date, status)
VALUES (1,1,'MONTHLY','2025-04-01','ACTIVE');

UPDATE subscriptions
SET plan_id = 2
WHERE subscription_id = 1;

DELETE FROM subscriptions
WHERE subscription_id = 1;

ALTER TRIGGER trg_prevent_downgrade
ON subscriptions
INSTEAD OF UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1
        FROM inserted i
        JOIN plans p ON i.plan_id = p.plan_id
        JOIN usage_log u ON i.tenant_id = u.tenant_id
        GROUP BY i.subscription_id, p.included_api_calls
        HAVING SUM(u.usage_units) > p.included_api_calls
    )
    BEGIN
        THROW 50001, 'Cannot downgrade plan due to high usage', 1;
    END

    UPDATE subscriptions
    SET plan_id = i.plan_id
    FROM inserted i
    WHERE subscriptions.subscription_id = i.subscription_id;
END;

-- Rule 2: Auto close subscription if invoice is overdue

CREATE TRIGGER trg_auto_close_subscription
ON invoices
AFTER INSERT
AS
BEGIN
    UPDATE s
    SET 
        end_date = GETDATE(),
        status = 'EXPIRED'
    FROM subscriptions s
    JOIN inserted i 
        ON s.tenant_id = i.tenant_id
    WHERE i.status = 'OVERDUE';
END;

-- Rule 4: Auto create invoice when subscription ends
CREATE TRIGGER trg_generate_invoice
ON subscriptions
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO invoices (
        tenant_id,
        billing_period_start,
        billing_period_end,
        total_amount,
        status
    )
    SELECT 
        i.tenant_id,
        d.start_date,
        i.end_date,
        0,                 -- can calculate later
        'PENDING'
    FROM inserted i
    JOIN deleted d 
        ON i.subscription_id = d.subscription_id
    WHERE 
        d.end_date IS NULL      -- before = active
        AND i.end_date IS NOT NULL;  -- now = ended
END;

UPDATE subscriptions
SET end_date = GETDATE()
WHERE subscription_id = 1;

select * from invoices
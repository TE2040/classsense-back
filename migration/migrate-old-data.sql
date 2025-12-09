-- Migrate users from old tables to new structure
INSERT INTO users (username, email, password, role, created_at)
SELECT 
    u.name as username,
    CONCAT(u.name, '@iotdash.com') as email,
    u.password,
    'USER' as role,
    NOW() as created_at
FROM user u
WHERE u.name NOT IN (SELECT username FROM users WHERE username IS NOT NULL);

-- Migrate admin users
INSERT INTO users (username, email, password, role, created_at)
SELECT 
    u.name as username,
    CONCAT(u.name, '@admin.iotdash.com') as email,
    u.password,
    u.role,
    NOW() as created_at
FROM users u
WHERE u.name NOT IN (SELECT username FROM users WHERE username IS NOT NULL);

-- Migrate gateways to devices
INSERT INTO devices (device_id, name, type, location, status, created_at, latitude, longitude, ip_address, mac_address, model)
SELECT 
    CONCAT('GATEWAY_', g.id) as device_id,
    g.name,
    'GATEWAY' as type,
    g.address_or_location as location,
    'ACTIVE' as status,
    NOW() as created_at,
    g.latitude,
    g.longitude,
    g.ip_address,
    g.mac_address,
    g.mark_or_model as model
FROM gateway g;

-- Migrate nodes to devices
INSERT INTO devices (device_id, name, type, location, status, created_at, latitude, longitude, ip_address, mac_address, model, parent_id)
SELECT 
    CONCAT('NODE_', n.id) as device_id,
    n.name,
    'NODE' as type,
    n.address_or_location as location,
    'ACTIVE' as status,
    NOW() as created_at,
    n.latitude,
    n.longitude,
    n.ip_address,
    n.mac_address,
    n.mark_or_model as model,
    (SELECT id FROM devices WHERE device_id = CONCAT('GATEWAY_', n.gateway_id)) as parent_id
FROM nodes n;

-- Migrate sensors to devices
INSERT INTO devices (device_id, name, type, status, created_at, parent_id)
SELECT 
    CONCAT('SENSOR_', s.id) as device_id,
    s.name,
    s.type as type,
    'ACTIVE' as status,
    NOW() as created_at,
    (SELECT id FROM devices WHERE device_id LIKE 'NODE_%' AND device_id = CONCAT('NODE_', s.node_id)) as parent_id
FROM sensors s;
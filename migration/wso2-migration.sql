-- Create WSO2 specific tables (these will be created automatically by WSO2)
-- But we need to ensure the database is properly configured

-- Update existing users to have proper roles for WSO2
UPDATE users SET role = 'Internal/admin' WHERE role = 'ADMIN';
UPDATE users SET role = 'Internal/user' WHERE role = 'USER';

-- Create WSO2 required tables (simplified - WSO2 will create these)
CREATE TABLE IF NOT EXISTS IDN_BASE_TABLE (
    PRODUCT_NAME VARCHAR(20),
    PRIMARY KEY (PRODUCT_NAME)
);

INSERT INTO IDN_BASE_TABLE VALUES ('WSO2 Identity Server');

-- Create API subscription tables (simplified)
CREATE TABLE IF NOT EXISTS AM_SUBSCRIBER (
    SUBSCRIBER_ID INTEGER AUTO_INCREMENT,
    USER_ID VARCHAR(255) NOT NULL,
    TENANT_ID INTEGER NOT NULL,
    EMAIL_ADDRESS VARCHAR(255) NULL,
    DATE_SUBSCRIBED TIMESTAMP NOT NULL,
    PRIMARY KEY (SUBSCRIBER_ID),
    UNIQUE (TENANT_ID,USER_ID)
);
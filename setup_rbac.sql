SELECT 'CREATE DATABASE prod_db'
WHERE NOT EXISTS (SELECT FROM pg_database WHERE datname = 'prod_db')\gexec

\c prod_db

CREATE TABLE IF NOT EXISTS app_records (
    id SERIAL PRIMARY KEY,
    record_name TEXT NOT NULL,
    created_at TIMESTAMP DEFAULT NOW()
);

DO $$
BEGIN
    IF NOT EXISTS (SELECT FROM pg_roles WHERE rolname = 'admin') THEN
        CREATE ROLE admin WITH LOGIN PASSWORD 'AdminPass123!' CREATEDB CREATEROLE;
    END IF;
    IF NOT EXISTS (SELECT FROM pg_roles WHERE rolname = 'app_user') THEN
        CREATE ROLE app_user WITH LOGIN PASSWORD 'AppPass123!';
    END IF;
    IF NOT EXISTS (SELECT FROM pg_roles WHERE rolname = 'read_only') THEN
        CREATE ROLE read_only WITH LOGIN PASSWORD 'ReadPass123!';
    END IF;
END $$;

REVOKE ALL ON DATABASE prod_db FROM PUBLIC;
GRANT ALL PRIVILEGES ON DATABASE prod_db TO admin;
GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA public TO admin;

GRANT CONNECT ON DATABASE prod_db TO app_user, read_only;
GRANT USAGE ON SCHEMA public TO app_user, read_only;
GRANT SELECT, INSERT, UPDATE, DELETE ON ALL TABLES IN SCHEMA public TO app_user;
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA public TO app_user;
GRANT SELECT ON ALL TABLES IN SCHEMA public TO read_only;

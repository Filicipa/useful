docker compose exec -T postgres psql -U postgres -d postgres -v ON_ERROR_STOP=1 <<'SQL'

-- Create a non-privileged application user
CREATE ROLE app_user WITH
    LOGIN
    PASSWORD 'your_secure_password' !!! Remove for PROD
    NOSUPERUSER
    NOCREATEDB
    NOCREATEROLE
    NOREPLICATION
    NOBYPASSRLS;

-- Transfer existing database ownership
ALTER DATABASE app_db OWNER TO app_user;

-- OR: Create a new database
-- CREATE DATABASE app_db OWNER app_user;

-- Restrict access from other users
REVOKE CONNECT ON DATABASE app_db FROM PUBLIC;

SQL

docker compose exec postgres psql -U postgres -d postgres \
    -c '\password app_user'
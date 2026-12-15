-- Create a non-privileged application user
CREATE ROLE app_user WITH
    LOGIN
    PASSWORD 'your_secure_password'
    NOSUPERUSER
    NOCREATEDB
    NOCREATEROLE
    NOREPLICATION
    NOBYPASSRLS;

-- OR
-- Transfer database ownership
ALTER DATABASE app_db OWNER TO app_user;

-- OR
-- Create a database owned by the application user
CREATE DATABASE app_db OWNER app_user;

-- Restrict access from other users
REVOKE CONNECT ON DATABASE app_db FROM PUBLIC;

-- Проверка владельца базы данных
SELECT
    datname,
    pg_get_userbyid(datdba) AS owner
FROM pg_database
WHERE datname = 'app_db';

-- Проверка атрибутов пользователя
SELECT
    rolname,
    rolsuper,
    rolcreatedb,
    rolcreaterole,
    rolreplication,
    rolbypassrls,
    rolcanlogin
FROM pg_roles
WHERE rolname = 'app_user';

-- Проверка членства в других ролях
-- Выполнять после подключения к созданной базе app_db:
SELECT
    rolname,
    pg_has_role('app_user', oid, 'MEMBER') AS is_member
FROM pg_roles
WHERE rolname <> 'app_user'
  AND pg_has_role('app_user', oid, 'MEMBER')
ORDER BY rolname;

-- Change user password
ALTER ROLE app_user WITH PASSWORD 'new_password';

-- Change database owner
ALTER DATABASE app_db OWNER TO app_user;

-- Allow another user to connect to the database
GRANT CONNECT ON DATABASE app_db TO another_user;

-- Revoke database access
REVOKE CONNECT ON DATABASE app_db FROM another_user;

-- Disable user login
ALTER ROLE app_user NOLOGIN;

-- Enable user login
ALTER ROLE app_user LOGIN;
-- Create a role
DO
$$
BEGIN
   IF NOT EXISTS (SELECT FROM pg_roles WHERE rolname = 'bloguser') THEN
      CREATE ROLE bloguser WITH LOGIN PASSWORD 'blogpass';
      ALTER ROLE bloguser CREATEDB;
   END IF;
END
$$;

-- Create the database if it doesn't exist
DO
$$
BEGIN
   IF NOT EXISTS (SELECT FROM pg_database WHERE datname = 'blogdb') THEN
      CREATE DATABASE blogdb OWNER bloguser;
   END IF;
END
$$;

-- Grant privileges
GRANT ALL PRIVILEGES ON DATABASE blogdb TO bloguser;

-- Example: Create a sample table and seed data
\c blogdb

CREATE TABLE IF NOT EXISTS posts (
    id SERIAL PRIMARY KEY,
    title VARCHAR(255) NOT NULL,
    content TEXT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

INSERT INTO posts (title, content)
VALUES 
('Hello World', 'This is the first blog post!'),
('Docker + Postgres', 'Running PostgreSQL inside Docker is easy!');

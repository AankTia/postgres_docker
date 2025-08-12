# PostgreSQL + pgAdmin Docker Compose

**PostgreSQL + pgAdmin Docker Compose** run with an **init SQL script** so the role, database, and any seed data are created automatically on the first run.

---

## **Updated Project Structure**

```md
my-postgres-setup/
├── docker-compose.yml
├── init/
│   └── init.sql
```

---

## **docker-compose.yml**

```yaml
version: "3.9"

services:
  postgres:
    image: postgres:16
    container_name: postgres
    restart: always
    environment:
      POSTGRES_USER: bloguser
      POSTGRES_PASSWORD: blogpass
      POSTGRES_DB: blogdb
    ports:
      - "5432:5432"
    volumes:
      - postgres_data:/var/lib/postgresql/data
      - ./init:/docker-entrypoint-initdb.d

  pgadmin:
    image: dpage/pgadmin4:8
    container_name: pgadmin_container
    restart: always
    environment:
      PGADMIN_DEFAULT_EMAIL: admin@example.com
      PGADMIN_DEFAULT_PASSWORD: admin123
    ports:
      - "5050:80"
    depends_on:
      - postgres
    volumes:
      - pgadmin_data:/var/lib/pgadmin

volumes:
  postgres_data:
  pgadmin_data:
```

---

## **init/init.sql**

This script runs **only once** when the volume is first created.

```sql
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
```

---

## **Run It**

```bash
docker-compose down -v  # remove old volumes so init.sql runs
docker-compose up -d
```

---

## **After Running**

* Visit **pgAdmin** at: `http://localhost:5050`
  Login: `admin@example.com` / `admin123`
* Connect to server from `pgadmin_container`:

  * Host: `postgres`
  * Port: `5432`
  * User: `bloguser`
  * Pass: `blogpass`
* Connect to the server outside docker container:

  * * Host: `localhost`
  * Port: `5431`
  * User: `bloguser`
  * Pass: `blogpass`

You’ll see:

* Database **blogdb**
* Table **posts** with sample data.

---

If you want, I can also make it so the SQL init script **automatically runs seed data updates every container restart**, instead of only on the first init. That would let you refresh seed data without deleting volumes.

Do you want me to make that version?

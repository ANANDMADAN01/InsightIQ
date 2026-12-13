# InsightIQ | Phase 1
# Purpose: Test Python connection with PostgreSQL.
# Database credentials are loaded from the local .env file.

import os
from dotenv import load_dotenv
from sqlalchemy import create_engine, text

# Load environment variables from project-root .env
load_dotenv()

# Read database settings without hardcoding credentials
host = os.getenv("DB_HOST")
port = os.getenv("DB_PORT")
database = os.getenv("DB_NAME")
username = os.getenv("DB_USER")
password = os.getenv("DB_PASSWORD")

# Build PostgreSQL connection URL
connection_url = (
    f"postgresql+psycopg2://{username}:{password}"
    f"@{host}:{port}/{database}"
)

# Create SQLAlchemy engine
engine = create_engine(connection_url)

# Open connection and execute a simple test query
with engine.connect() as connection:
    result = connection.execute(text("SELECT COUNT(*) FROM customers"))
    customer_count = result.scalar()

    print("PostgreSQL connection successful!")
    print("Customers found:", customer_count)

# Close the engine's connection pool
engine.dispose()
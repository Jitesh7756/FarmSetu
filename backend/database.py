
import os
from pathlib import Path

from sqlalchemy import create_engine
from sqlalchemy.orm import declarative_base, sessionmaker
from dotenv import load_dotenv


# Load local backend settings before reading DATABASE_URL.
load_dotenv(Path(__file__).resolve().parent / ".env", override=False)


# Local development uses SQLite by default.
# Cloud deployment can provide DATABASE_URL through environment variables.
LOCAL_DATABASE_PATH = Path(__file__).resolve().parent / "farmsetu.db"

DATABASE_URL = os.getenv("DATABASE_URL", "").strip()

if not DATABASE_URL:
    DATABASE_URL = f"sqlite:///{LOCAL_DATABASE_PATH.as_posix()}"

# Use the installed psycopg 3 driver for PostgreSQL URLs.
elif DATABASE_URL.startswith("postgres://"):
    DATABASE_URL = DATABASE_URL.replace(
        "postgres://",
        "postgresql+psycopg://",
        1
    )

elif DATABASE_URL.startswith("postgresql://"):
    DATABASE_URL = DATABASE_URL.replace(
        "postgresql://",
        "postgresql+psycopg://",
        1
    )

# Configure connection settings based on the database type.
if DATABASE_URL.startswith("sqlite"):
    engine = create_engine(
        DATABASE_URL,
        connect_args={"check_same_thread": False}
    )
else:
    engine = create_engine(
        DATABASE_URL,
        pool_pre_ping=True
    )

# Create database sessions.
SessionLocal = sessionmaker(
    autocommit=False,
    autoflush=False,
    bind=engine
)

# Base class for database tables.
Base = declarative_base()

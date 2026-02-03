"""
Database Connection Management
Async connection pool with health checks
"""

import asyncpg
from sqlalchemy.ext.asyncio import create_async_engine, AsyncSession, async_sessionmaker
from sqlalchemy.pool import NullPool
from contextlib import asynccontextmanager
from typing import AsyncGenerator
import logging

from config.settings import settings

logger = logging.getLogger(__name__)


# ============================================
# SQLAlchemy Async Engine
# ============================================

# Create async engine with lightweight settings
engine = create_async_engine(
    settings.database_url,
    echo=settings.debug,  # Log SQL queries in debug mode
    pool_size=10,  # Reduced from default 20
    max_overflow=5,  # Reduced from default 10
    pool_pre_ping=True,  # Verify connections before use
    pool_recycle=3600,  # Recycle connections after 1 hour
    connect_args={
        "server_settings": {
            "application_name": "voc_analytics",
            "jit": "off"  # Disable JIT for lightweight mode
        },
        "command_timeout": 60,
        "timeout": 10
    }
)

# Create session factory
AsyncSessionLocal = async_sessionmaker(
    engine,
    class_=AsyncSession,
    expire_on_commit=False,
    autocommit=False,
    autoflush=False
)


# ============================================
# Database Session Dependency
# ============================================

async def get_db() -> AsyncGenerator[AsyncSession, None]:
    """
    FastAPI dependency for database sessions
    
    Usage:
        @app.get("/posts")
        async def get_posts(db: AsyncSession = Depends(get_db)):
            result = await db.execute(select(Post))
            return result.scalars().all()
    """
    async with AsyncSessionLocal() as session:
        try:
            yield session
            await session.commit()
        except Exception as e:
            await session.rollback()
            logger.error(f"Database session error: {e}")
            raise
        finally:
            await session.close()


@asynccontextmanager
async def get_db_context() -> AsyncGenerator[AsyncSession, None]:
    """
    Context manager for database sessions (outside FastAPI)
    
    Usage:
        async with get_db_context() as db:
            result = await db.execute(query)
    """
    async with AsyncSessionLocal() as session:
        try:
            yield session
            await session.commit()
        except Exception as e:
            await session.rollback()
            logger.error(f"Database context error: {e}")
            raise
        finally:
            await session.close()


# ============================================
# Raw Asyncpg Pool (for high-performance queries)
# ============================================

_pg_pool: asyncpg.Pool = None


async def create_pg_pool() -> asyncpg.Pool:
    """Create asyncpg connection pool for high-performance queries"""
    global _pg_pool
    
    if _pg_pool is None:
        logger.info("Creating asyncpg connection pool...")
        _pg_pool = await asyncpg.create_pool(
            host=settings.db_host,
            port=settings.db_port,
            user=settings.db_user,
            password=settings.db_password,
            database=settings.db_name,
            min_size=2,
            max_size=10,
            command_timeout=60,
            server_settings={
                "application_name": "voc_analytics_pool",
                "jit": "off"
            }
        )
        logger.info("Asyncpg pool created successfully")
    
    return _pg_pool


async def close_pg_pool():
    """Close asyncpg connection pool"""
    global _pg_pool
    
    if _pg_pool is not None:
        logger.info("Closing asyncpg connection pool...")
        await _pg_pool.close()
        _pg_pool = None
        logger.info("Asyncpg pool closed")


async def get_pg_connection():
    """
    Get a connection from the pool
    
    Usage:
        async with get_pg_connection() as conn:
            result = await conn.fetch("SELECT * FROM posts")
    """
    pool = await create_pg_pool()
    async with pool.acquire() as connection:
        yield connection


# ============================================
# Health Check
# ============================================

async def check_database_health() -> dict:
    """
    Check database connection and return health status
    
    Returns:
        dict: Health status with connection info
    """
    try:
        pool = await create_pg_pool()
        async with pool.acquire() as conn:
            # Test query
            result = await conn.fetchval("SELECT 1")
            
            # Get database size
            db_size = await conn.fetchval("""
                SELECT pg_size_pretty(pg_database_size($1))
            """, settings.db_name)
            
            # Get connection count
            conn_count = await conn.fetchval("""
                SELECT count(*) FROM pg_stat_activity 
                WHERE datname = $1
            """, settings.db_name)
            
            # Get table count
            table_count = await conn.fetchval("""
                SELECT count(*) FROM information_schema.tables 
                WHERE table_schema = 'public'
            """)
            
            return {
                "status": "healthy",
                "database": settings.db_name,
                "size": db_size,
                "connections": conn_count,
                "tables": table_count,
                "test_query": result == 1
            }
    
    except Exception as e:
        logger.error(f"Database health check failed: {e}")
        return {
            "status": "unhealthy",
            "error": str(e)
        }


# ============================================
# Database Initialization
# ============================================

async def init_database():
    """
    Initialize database connection and verify schema
    Run on application startup
    """
    logger.info("Initializing database connection...")
    
    try:
        # Create asyncpg pool
        await create_pg_pool()
        
        # Test connection
        health = await check_database_health()
        
        if health["status"] == "healthy":
            logger.info(f"✓ Database connected: {settings.db_name}")
            logger.info(f"✓ Database size: {health['size']}")
            logger.info(f"✓ Active connections: {health['connections']}")
            logger.info(f"✓ Tables: {health['tables']}")
        else:
            logger.error(f"✗ Database unhealthy: {health.get('error')}")
            raise Exception("Database health check failed")
        
        # Verify TimescaleDB extension
        pool = await create_pg_pool()
        async with pool.acquire() as conn:
            has_timescaledb = await conn.fetchval("""
                SELECT EXISTS(
                    SELECT 1 FROM pg_extension WHERE extname = 'timescaledb'
                )
            """)
            
            if has_timescaledb:
                logger.info("✓ TimescaleDB extension enabled")
            else:
                logger.warning("⚠ TimescaleDB extension not found")
        
        logger.info("Database initialization complete")
        
    except Exception as e:
        logger.error(f"Database initialization failed: {e}")
        raise


async def close_database():
    """
    Close database connections
    Run on application shutdown
    """
    logger.info("Closing database connections...")
    
    try:
        # Close asyncpg pool
        await close_pg_pool()
        
        # Dispose SQLAlchemy engine
        await engine.dispose()
        
        logger.info("Database connections closed successfully")
    
    except Exception as e:
        logger.error(f"Error closing database: {e}")


# ============================================
# Utility Functions
# ============================================

async def execute_raw_query(query: str, *args):
    """
    Execute raw SQL query using asyncpg
    
    Args:
        query: SQL query string
        *args: Query parameters
        
    Returns:
        Query result
    """
    pool = await create_pg_pool()
    async with pool.acquire() as conn:
        return await conn.fetch(query, *args)


async def execute_raw_query_one(query: str, *args):
    """
    Execute raw SQL query and return single row
    
    Args:
        query: SQL query string
        *args: Query parameters
        
    Returns:
        Single row result
    """
    pool = await create_pg_pool()
    async with pool.acquire() as conn:
        return await conn.fetchrow(query, *args)


async def execute_raw_query_value(query: str, *args):
    """
    Execute raw SQL query and return single value
    
    Args:
        query: SQL query string
        *args: Query parameters
        
    Returns:
        Single value result
    """
    pool = await create_pg_pool()
    async with pool.acquire() as conn:
        return await conn.fetchval(query, *args)


# Export commonly used items
__all__ = [
    "engine",
    "AsyncSessionLocal",
    "get_db",
    "get_db_context",
    "get_pg_connection",
    "check_database_health",
    "init_database",
    "close_database",
    "execute_raw_query",
    "execute_raw_query_one",
    "execute_raw_query_value"
]

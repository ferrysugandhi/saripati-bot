# Saripati Supplier Finder Bot
# Development/Testing Container

FROM python:3.11-slim

LABEL maintainer="ferrysugandhi@gmail.com"
LABEL description="Saripati Supplier Finder Bot - Development Container"
LABEL version="dev"

# Set working directory
WORKDIR /app

# Install system dependencies
RUN apt-get update && apt-get install -y \
    gcc \
    curl \
    && rm -rf /var/lib/apt/lists/*

# Copy requirements first (for better caching)
COPY requirements.txt .

# Install Python dependencies
RUN pip install --no-cache-dir --upgrade pip && \
    pip install --no-cache-dir -r requirements.txt

# Copy application code
COPY . .

# Create non-root user
RUN groupadd -r saripati && useradd -r -g saripati saripati
RUN chown -R saripati:saripati /app
USER saripati

# Environment variables
ENV PYTHONPATH=/app
ENV PYTHONUNBUFFERED=1

# Health check
HEALTHCHECK --interval=30s --timeout=10s --start-period=60s --retries=3 \
    CMD curl -f http://localhost:8000/health || exit 1

# Expose port (untuk webhook mode)
EXPOSE 8000

# Default command (development mode)
CMD ["python", "main.py"]
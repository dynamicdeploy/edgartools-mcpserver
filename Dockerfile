# EdgarTools MCP Server Docker Image
# This image provides the Model Context Protocol server for EdgarTools

FROM python:3.11-slim

# Set working directory
WORKDIR /app

# Set environment variables
ENV PYTHONUNBUFFERED=1 \
    PYTHONDONTWRITEBYTECODE=1 \
    PIP_NO_CACHE_DIR=1 \
    PIP_DISABLE_PIP_VERSION_CHECK=1

# Install system dependencies
RUN apt-get update && apt-get install -y --no-install-recommends \
    gcc \
    g++ \
    && rm -rf /var/lib/apt/lists/*

# Install EdgarTools with AI dependencies
# This installs edgartools with the [ai] optional dependencies (mcp, tiktoken)
RUN pip install --upgrade pip && \
    pip install "edgartools[ai]"

# Create a non-root user for security
RUN useradd -m -u 1000 mcpuser && \
    chown -R mcpuser:mcpuser /app

# Switch to non-root user
USER mcpuser

# The MCP server communicates via stdio (stdin/stdout)
# No exposed ports needed as it uses stdio transport
# Entry point runs the MCP server
ENTRYPOINT ["python", "-m", "edgar.ai"]

# Metadata
LABEL maintainer="hackerdogs" \
      description="EdgarTools MCP Server - Model Context Protocol server for SEC filing data" \
      version="latest"


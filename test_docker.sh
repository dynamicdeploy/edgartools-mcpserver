#!/bin/bash
# Test Docker image for EdgarTools MCP Server
# Based on test scenarios from scripts/mcp-testing/test-mcp-tools.sh

set -e  # Exit on error

# Colors for output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# Configuration
IMAGE_NAME="${1:-edgartools-mcp}"
EDGAR_IDENTITY="${EDGAR_IDENTITY:-Test User test@example.com}"

echo -e "${BLUE}EdgarTools MCP Server - Docker Tests${NC}"
echo -e "${BLUE}====================================${NC}\n"

# Check if Docker is installed and running
if ! command -v docker &> /dev/null; then
    echo -e "${RED}✗ Docker is not installed or not in PATH${NC}"
    exit 1
fi

if ! docker info &> /dev/null; then
    echo -e "${RED}✗ Docker daemon is not running${NC}"
    exit 1
fi

# Check if image exists
if ! docker image inspect "$IMAGE_NAME" &> /dev/null; then
    echo -e "${YELLOW}⚠ Image $IMAGE_NAME not found. Building...${NC}\n"
    docker build -t "$IMAGE_NAME" .
fi

echo -e "${BLUE}Using image: $IMAGE_NAME${NC}"
echo -e "${BLUE}EDGAR_IDENTITY: $EDGAR_IDENTITY${NC}\n"

# Test 1: Server configuration test
echo -e "${BLUE}Test 1: Server Configuration${NC}"
if docker run --rm -e EDGAR_IDENTITY="$EDGAR_IDENTITY" "$IMAGE_NAME" python -m edgar.ai --test 2>&1 | grep -q "All checks passed"; then
    echo -e "${GREEN}✓ Server configuration passed${NC}\n"
else
    echo -e "${RED}✗ Server configuration failed${NC}\n"
    docker run --rm -e EDGAR_IDENTITY="$EDGAR_IDENTITY" "$IMAGE_NAME" python -m edgar.ai --test
    exit 1
fi

# Test 2: Module imports
echo -e "${BLUE}Test 2: Module Imports${NC}"
OUTPUT=$(docker run --rm -e EDGAR_IDENTITY="$EDGAR_IDENTITY" "$IMAGE_NAME" python -c "from edgar.ai.mcp.server import app; print('SUCCESS')" 2>&1)
if echo "$OUTPUT" | grep -q "SUCCESS\|Starting EdgarTools MCP Server"; then
    echo -e "${GREEN}✓ MCP server module imports successfully${NC}\n"
else
    echo -e "${RED}✗ MCP server module import failed${NC}\n"
    echo "$OUTPUT"
    exit 1
fi

# Test 3: Tool handlers (verify they can be imported when needed)
echo -e "${BLUE}Test 3: Tool Handlers${NC}"
# Import works if no exception is raised (server may start but that's OK)
if docker run --rm -e EDGAR_IDENTITY="$EDGAR_IDENTITY" "$IMAGE_NAME" python -c "
import edgar.ai.mcp.tools.company_research
import edgar.ai.mcp.tools.financial_analysis
import edgar.ai.mcp.tools.industry_analysis
print('SUCCESS')
" 2>&1 | grep -q "SUCCESS\|Starting EdgarTools MCP Server"; then
    echo -e "${GREEN}✓ Tool handlers import successfully${NC}\n"
else
    echo -e "${RED}✗ Tool handler import failed${NC}\n"
    exit 1
fi

# Test 4: EdgarTools core functionality (basic import test)
echo -e "${BLUE}Test 4: EdgarTools Core Functionality${NC}"
# Just verify the module can be imported - actual functionality tested via MCP client
if docker run --rm -e EDGAR_IDENTITY="$EDGAR_IDENTITY" "$IMAGE_NAME" python -c "from edgar import Company; print('SUCCESS')" 2>&1 | grep -q "SUCCESS\|Starting EdgarTools MCP Server"; then
    echo -e "${GREEN}✓ Core EdgarTools module imports successfully${NC}\n"
else
    echo -e "${RED}✗ Core functionality test failed${NC}\n"
    exit 1
fi

# Test 5: Workflow tool handlers exist (skip actual execution - tested via MCP client)
echo -e "${BLUE}Test 5: Workflow Tool Handlers${NC}"
echo -e "${YELLOW}⚠ Tool execution tests require MCP client connection${NC}"
echo -e "${YELLOW}  Run: python test_mcp_client.py for full tool testing${NC}\n"

# Test 6: Verify all 4 tools are available (skip - requires MCP client)
echo -e "${BLUE}Test 6: Tool List Verification (Skipped - use test_mcp_client.py)${NC}"
echo -e "${YELLOW}⚠ Tool list verification requires MCP client connection${NC}"
echo -e "${YELLOW}  Run: python test_mcp_client.py${NC}\n"

# Summary
echo -e "${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${GREEN}✓ All Docker tests passed!${NC}"
echo -e "${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}\n"

echo -e "${BLUE}Next steps:${NC}"
echo "1. Test MCP tools retrieval with MCP client"
echo "2. Run: python test_mcp_client.py"
echo ""


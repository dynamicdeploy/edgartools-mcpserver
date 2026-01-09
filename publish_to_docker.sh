#!/bin/bash
# Build and publish EdgarTools MCP Server Docker image to hackerdogs Docker Hub account

set -e  # Exit on error

# Configuration
DOCKER_USER="hackerdogs"
IMAGE_NAME="edgartools-mcp"
FULL_IMAGE_NAME="${DOCKER_USER}/${IMAGE_NAME}"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${GREEN}EdgarTools MCP Server - Docker Build & Publish${NC}"
echo "=========================================="
echo ""

# Check if Docker is installed and running
if ! command -v docker &> /dev/null; then
    echo -e "${RED}Error: Docker is not installed or not in PATH${NC}"
    exit 1
fi

if ! docker info &> /dev/null; then
    echo -e "${RED}Error: Docker daemon is not running${NC}"
    exit 1
fi

# Check if user is logged in to Docker Hub
if ! docker info | grep -q "Username"; then
    echo -e "${YELLOW}Warning: Not logged in to Docker Hub${NC}"
    echo "You may need to run: docker login"
    echo ""
fi

# Get version from edgartools if available (optional)
VERSION="latest"
if [ -d "../edgartools" ] && [ -f "../edgartools/edgar/__about__.py" ]; then
    # Try to extract version from __about__.py
    VERSION=$(grep -oP '__version__ = ["\x27]\K[^"\x27]+' ../edgartools/edgar/__about__.py 2>/dev/null || echo "latest")
    echo -e "${GREEN}Detected EdgarTools version: ${VERSION}${NC}"
else
    echo -e "${YELLOW}Using default version tag: ${VERSION}${NC}"
fi

echo ""
echo -e "${GREEN}Building Docker image...${NC}"
echo "Image: ${FULL_IMAGE_NAME}:${VERSION}"
echo ""

# Build the image
docker build -t "${FULL_IMAGE_NAME}:${VERSION}" \
             -t "${FULL_IMAGE_NAME}:latest" \
             -f Dockerfile \
             .

if [ $? -ne 0 ]; then
    echo -e "${RED}Error: Docker build failed${NC}"
    exit 1
fi

echo ""
echo -e "${GREEN}Build successful!${NC}"
echo ""

# Ask for confirmation before pushing
read -p "Do you want to push the image to Docker Hub? (y/N): " -n 1 -r
echo ""

if [[ $REPLY =~ ^[Yy]$ ]]; then
    echo ""
    echo -e "${GREEN}Pushing ${FULL_IMAGE_NAME}:${VERSION}...${NC}"
    docker push "${FULL_IMAGE_NAME}:${VERSION}"
    
    if [ $? -ne 0 ]; then
        echo -e "${RED}Error: Failed to push ${VERSION} tag${NC}"
        exit 1
    fi
    
    # Push latest tag if version is not "latest"
    if [ "${VERSION}" != "latest" ]; then
        echo ""
        echo -e "${GREEN}Pushing ${FULL_IMAGE_NAME}:latest...${NC}"
        docker push "${FULL_IMAGE_NAME}:latest"
        
        if [ $? -ne 0 ]; then
            echo -e "${RED}Error: Failed to push latest tag${NC}"
            exit 1
        fi
    fi
    
    echo ""
    echo -e "${GREEN}✓ Successfully published to Docker Hub!${NC}"
    echo ""
    echo "Image available at:"
    echo "  - ${FULL_IMAGE_NAME}:${VERSION}"
    echo "  - ${FULL_IMAGE_NAME}:latest"
    echo ""
    echo "To use the image:"
    echo "  docker run -i ${FULL_IMAGE_NAME}:latest"
    echo ""
    echo "Or in MCP client configuration:"
    echo "  \"command\": \"docker\","
    echo "  \"args\": [\"run\", \"-i\", \"${FULL_IMAGE_NAME}:latest\"],"
    echo "  \"env\": {"
    echo "    \"EDGAR_IDENTITY\": \"Your Name your.email@example.com\""
    echo "  }"
else
    echo ""
    echo -e "${YELLOW}Image built but not pushed.${NC}"
    echo "To push manually, run:"
    echo "  docker push ${FULL_IMAGE_NAME}:${VERSION}"
    echo "  docker push ${FULL_IMAGE_NAME}:latest"
fi


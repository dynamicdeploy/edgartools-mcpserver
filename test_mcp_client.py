#!/usr/bin/env python3
"""
Test MCP tools retrieval using MCP client on Docker.

This script tests the MCP server running in Docker by:
1. Connecting to the Docker container via stdio
2. Listing available tools
3. Testing tool retrieval and validation
"""

import asyncio
import json
import subprocess
import sys
from typing import Any

try:
    from mcp import ClientSession, StdioServerParameters
    from mcp.client.stdio import stdio_client
except ImportError:
    print("Error: MCP client not installed")
    print("Install with: pip install mcp")
    sys.exit(1)


async def test_mcp_tools_docker(image_name: str = "edgartools-mcp", edgar_identity: str = "Test User test@example.com"):
    """Test MCP tools retrieval from Docker container."""
    
    print("=" * 60)
    print("EdgarTools MCP Server - Docker Client Test")
    print("=" * 60)
    print(f"Image: {image_name}")
    print(f"EDGAR_IDENTITY: {edgar_identity}")
    print()
    
    # Prepare Docker command
    docker_cmd = [
        "docker", "run", "-i", "--rm",
        "-e", f"EDGAR_IDENTITY={edgar_identity}",
        image_name
    ]
    
    print("Starting Docker container...")
    print(f"Command: {' '.join(docker_cmd)}")
    print()
    
    # Create stdio server parameters for Docker
    server_params = StdioServerParameters(
        command="docker",
        args=["run", "-i", "--rm", "-e", f"EDGAR_IDENTITY={edgar_identity}", image_name]
    )
    
    try:
        # Connect to MCP server via stdio
        async with stdio_client(server_params) as (read, write):
            async with ClientSession(read, write) as session:
                # Initialize the session
                await session.initialize()
                
                print("✓ Connected to MCP server")
                print()
                
                # Test 1: List tools
                print("Test 1: Listing available tools...")
                tools_result = await session.list_tools()
                tools = tools_result.tools
                
                print(f"✓ Found {len(tools)} tools:")
                print()
                
                expected_tools = [
                    "edgar_company_research",
                    "edgar_analyze_financials",
                    "edgar_industry_overview",
                    "edgar_compare_industry_companies"
                ]
                
                found_tools = [tool.name for tool in tools]
                
                # Verify all expected tools are present
                all_found = True
                for expected in expected_tools:
                    if expected in found_tools:
                        print(f"  ✓ {expected}")
                    else:
                        print(f"  ✗ {expected} (missing)")
                        all_found = False
                
                if not all_found:
                    print(f"\n✗ Missing expected tools")
                    print(f"Expected: {expected_tools}")
                    print(f"Found: {found_tools}")
                    return False
                
                print()
                
                # Test 2: Verify tool schemas
                print("Test 2: Verifying tool schemas...")
                schema_errors = []
                
                for tool in tools:
                    if not tool.inputSchema:
                        schema_errors.append(f"{tool.name}: Missing inputSchema")
                        continue
                    
                    schema = tool.inputSchema
                    if not isinstance(schema, dict):
                        schema_errors.append(f"{tool.name}: inputSchema is not a dict")
                        continue
                    
                    # Check for required fields
                    if "type" not in schema:
                        schema_errors.append(f"{tool.name}: Missing 'type' in schema")
                    
                    if "properties" not in schema:
                        schema_errors.append(f"{tool.name}: Missing 'properties' in schema")
                    
                    print(f"  ✓ {tool.name}: Schema valid")
                
                if schema_errors:
                    print("\n✗ Schema validation errors:")
                    for error in schema_errors:
                        print(f"  - {error}")
                    return False
                
                print()
                
                # Test 3: Test tool details
                print("Test 3: Checking tool details...")
                for tool in tools:
                    print(f"  Tool: {tool.name}")
                    print(f"    Description: {tool.description[:60]}..." if len(tool.description) > 60 else f"    Description: {tool.description}")
                    
                    # Check required parameters
                    if tool.inputSchema and "required" in tool.inputSchema:
                        required = tool.inputSchema["required"]
                        print(f"    Required params: {', '.join(required)}")
                    
                    print()
                
                # Test 4: Test a simple tool call (company research with minimal data)
                print("Test 4: Testing tool call (edgar_company_research)...")
                try:
                    result = await session.call_tool(
                        "edgar_company_research",
                        {
                            "identifier": "AAPL",
                            "detail_level": "minimal",
                            "include_financials": False,
                            "include_filings": False
                        }
                    )
                    
                    if result.content:
                        print(f"  ✓ Tool call successful")
                        print(f"  Response length: {len(str(result.content))} characters")
                        # Show first 200 chars of response
                        response_preview = str(result.content[0].text if hasattr(result.content[0], 'text') else result.content[0])[:200]
                        print(f"  Preview: {response_preview}...")
                    else:
                        print(f"  ⚠ Tool call returned empty content")
                    
                except Exception as e:
                    print(f"  ✗ Tool call failed: {e}")
                    return False
                
                print()
                
                # Summary
                print("=" * 60)
                print("✓ All MCP client tests passed!")
                print("=" * 60)
                print()
                print("Available tools:")
                for tool in tools:
                    print(f"  - {tool.name}: {tool.description[:80]}...")
                
                return True
                
    except subprocess.CalledProcessError as e:
        print(f"✗ Docker command failed: {e}")
        return False
    except Exception as e:
        print(f"✗ Test failed: {e}")
        import traceback
        traceback.print_exc()
        return False


def main():
    """Main entry point."""
    import argparse
    
    parser = argparse.ArgumentParser(description="Test MCP tools retrieval from Docker")
    parser.add_argument(
        "--image",
        default="edgartools-mcp",
        help="Docker image name (default: edgartools-mcp)"
    )
    parser.add_argument(
        "--identity",
        default="Test User test@example.com",
        help="EDGAR_IDENTITY value (default: Test User test@example.com)"
    )
    
    args = parser.parse_args()
    
    success = asyncio.run(test_mcp_tools_docker(args.image, args.identity))
    sys.exit(0 if success else 1)


if __name__ == "__main__":
    main()


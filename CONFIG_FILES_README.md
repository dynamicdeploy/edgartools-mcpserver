# MCP Configuration Files Quick Reference

This directory contains ready-to-use configuration files for the EdgarTools MCP server.

## Configuration Files

### For Python Installation

| File | Client | Platform | Description |
|------|--------|----------|-------------|
| `mcp-config-claude-desktop-macos.json` | Claude Desktop | macOS | Standard Python installation |
| `mcp-config-claude-desktop-windows.json` | Claude Desktop | Windows | Standard Python installation |
| `mcp-config-custom-python.json` | Any | Any | Custom Python path (update path) |
| `mcp-config-cline-vscode.json` | Cline | VS Code | VS Code extension |
| `mcp-config-continue-dev.json` | Continue.dev | Any | Continue.dev IDE integration |

### For Docker Installation

| File | Client | Platform | Description |
|------|--------|----------|-------------|
| `mcp-config-docker.json` | Any | Any | Docker container deployment |

### Reference Files

| File | Purpose |
|------|---------|
| `mcp-config-example.env` | Environment variables reference |
| `MCP_CONFIGURATION.md` | Complete setup guide |

## Quick Setup

1. **Choose your deployment method:**
   - Python: Use files starting with `mcp-config-claude-desktop-*` or `mcp-config-custom-python.json`
   - Docker: Use `mcp-config-docker.json`

2. **Select your client:**
   - Claude Desktop: Use `mcp-config-claude-desktop-*.json`
   - Cline: Use `mcp-config-cline-vscode.json`
   - Continue.dev: Use `mcp-config-continue-dev.json`

3. **Update `EDGAR_IDENTITY`:**
   - Replace `"Your Name your.email@example.com"` with your actual information
   - Required by SEC regulations

4. **Copy to your client's config location:**
   - See `MCP_CONFIGURATION.md` for specific locations

## File Locations by Client

### Claude Desktop
- **macOS**: `~/Library/Application Support/Claude/claude_desktop_config.json`
- **Windows**: `%APPDATA%\Claude\claude_desktop_config.json`

### Cline (VS Code)
- **Location**: `.vscode/cline_mcp_settings.json` in your project

### Continue.dev
- **Location**: `~/.continue/config.json`

## Environment Variables

All configuration files include the `EDGAR_IDENTITY` environment variable. See `mcp-config-example.env` for optional variables.

**Required:**
- `EDGAR_IDENTITY`: Your name and email (format: `"Your Name your.email@example.com"`)

**Optional:**
- `EDGAR_CACHE_DIR`: Custom cache directory
- `EDGAR_USER_AGENT`: Custom user agent string

## Testing

After configuration, test your setup:

```bash
# Python installation
python -m edgar.ai --test

# Docker installation
docker run --rm -e EDGAR_IDENTITY="Your Name your.email@example.com" hackerdogs/edgartools-mcp:latest python -m edgar.ai --test
```

## Need Help?

See `MCP_CONFIGURATION.md` for detailed setup instructions and troubleshooting.


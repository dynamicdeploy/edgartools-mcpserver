# EdgarTools MCP Server Configuration Guide

This guide provides ready-to-use configuration files for different MCP clients and deployment options.

## Quick Start

1. **Choose your deployment method** (Python or Docker)
2. **Select the appropriate configuration file** for your MCP client
3. **Update the `EDGAR_IDENTITY`** environment variable with your information
4. **Copy the configuration** to your MCP client's config file

## Configuration Files

### For Python Installation

#### Claude Desktop (macOS)
- **File**: `mcp-config-claude-desktop-macos.json`
- **Location**: `~/Library/Application Support/Claude/claude_desktop_config.json`
- **Command**: `python3`

#### Claude Desktop (Windows)
- **File**: `mcp-config-claude-desktop-windows.json`
- **Location**: `%APPDATA%\Claude\claude_desktop_config.json`
- **Command**: `python`

#### Custom Python Path
- **File**: `mcp-config-custom-python.json`
- **Use when**: You have a specific Python installation or virtual environment
- **Update**: Change `/path/to/your/python` to your actual Python path

#### Cline (VS Code Extension)
- **File**: `mcp-config-cline-vscode.json`
- **Location**: `.vscode/cline_mcp_settings.json` in your project
- **Command**: `python3` (or `python` on Windows)

#### Continue.dev
- **File**: `mcp-config-continue-dev.json`
- **Location**: `~/.continue/config.json`
- **Command**: `python3`

### For Docker Installation

#### Docker (All Platforms)
- **File**: `mcp-config-docker.json`
- **Works with**: Any MCP client
- **Requires**: Docker installed and `hackerdogs/edgartools-mcp:latest` image pulled

## Environment Variables

### Required Variables

#### `EDGAR_IDENTITY`
- **Description**: Your identity for SEC API requests (required by SEC regulations)
- **Format**: `"Your Name your.email@example.com"`
- **Example**: `"John Doe john.doe@example.com"`
- **Important**: Replace with your actual name and email address

### Optional Variables

You can add additional environment variables to the `env` section if needed:

```json
{
  "mcpServers": {
    "edgartools": {
      "command": "python3",
      "args": ["-m", "edgar.ai"],
      "env": {
        "EDGAR_IDENTITY": "Your Name your.email@example.com",
        "EDGAR_CACHE_DIR": "/path/to/cache",
        "EDGAR_USER_AGENT": "Custom User Agent"
      }
    }
  }
}
```

## Installation Methods

### Method 1: Python Installation (Recommended)

**Prerequisites:**
- Python 3.10 or higher
- pip

**Installation:**
```bash
pip install "edgartools[ai]"
```

**Verification:**
```bash
python -m edgar.ai --test
```

**Configuration:**
Use one of the Python-based configuration files above.

### Method 2: Docker Installation

**Prerequisites:**
- Docker installed and running

**Installation:**
```bash
docker pull hackerdogs/edgartools-mcp:latest
```

**Verification:**
```bash
docker run --rm -e EDGAR_IDENTITY="Test User test@example.com" hackerdogs/edgartools-mcp:latest python -m edgar.ai --test
```

**Configuration:**
Use `mcp-config-docker.json` configuration file.

## Setup Instructions by Client

### Claude Desktop

1. **Locate your config file:**
   - **macOS**: `~/Library/Application Support/Claude/claude_desktop_config.json`
   - **Windows**: `%APPDATA%\Claude\claude_desktop_config.json`

2. **Open the config file** (create if it doesn't exist)

3. **Merge the configuration:**
   - If the file already has `mcpServers`, add `edgartools` to the existing object
   - If the file is empty or doesn't exist, copy the entire configuration

4. **Update `EDGAR_IDENTITY`** with your information

5. **Save and restart Claude Desktop**

6. **Verify**: Look for the MCP indicator (🔨) in the bottom-right corner

**Example merged configuration:**
```json
{
  "mcpServers": {
    "other-server": {
      "command": "..."
    },
    "edgartools": {
      "command": "python3",
      "args": ["-m", "edgar.ai"],
      "env": {
        "EDGAR_IDENTITY": "Your Name your.email@example.com"
      }
    }
  }
}
```

### Cline (VS Code)

1. **Create or edit**: `.vscode/cline_mcp_settings.json` in your project root

2. **Copy the configuration** from `mcp-config-cline-vscode.json`

3. **Update `EDGAR_IDENTITY`** with your information

4. **Reload VS Code** or restart the Cline extension

### Continue.dev

1. **Locate config file**: `~/.continue/config.json`

2. **Open and merge** the configuration from `mcp-config-continue-dev.json`

3. **Update `EDGAR_IDENTITY`** with your information

4. **Restart Continue.dev**

## Testing Your Configuration

### Test Python Installation
```bash
python -m edgar.ai --test
```

### Test Docker Installation
```bash
docker run --rm -e EDGAR_IDENTITY="Your Name your.email@example.com" hackerdogs/edgartools-mcp:latest python -m edgar.ai --test
```

### Test MCP Connection
Once configured in your MCP client, try these prompts:
- "Research Apple Inc with financials"
- "Analyze Tesla's income statement for the last 4 quarters"
- "Get the latest 10-K filings"

## Troubleshooting

### Server Won't Start

**Check Python installation:**
```bash
python --version  # Should be 3.10+
python -m edgar.ai --test
```

**Check Docker:**
```bash
docker --version
docker run --rm hackerdogs/edgartools-mcp:latest python --version
```

### "Module not found" Error

**Install dependencies:**
```bash
pip install "edgartools[ai]"
```

### "EDGAR_IDENTITY not set" Warning

This is a warning, not an error. The server will work but SEC API requests may fail. Set the `EDGAR_IDENTITY` environment variable in your configuration.

### Docker Permission Errors

On Linux, you may need to add your user to the docker group:
```bash
sudo usermod -aG docker $USER
# Log out and back in
```

## Available Tools

Once configured, your MCP client will have access to these tools:

1. **edgar_company_research** - Get company overview, financials, and filings
2. **edgar_analyze_financials** - Detailed financial statement analysis
3. **edgar_industry_overview** - Industry sector analysis
4. **edgar_compare_industry_companies** - Compare companies within an industry

## Security Notes

- The `EDGAR_IDENTITY` is required by SEC regulations for API requests
- MCP servers run as subprocesses with your user permissions
- Docker containers run with the user specified in the Dockerfile (non-root)
- No authentication is required for local MCP connections

## Support

For more information, see:
- [MCP Quickstart Guide](../edgartools/edgar/ai/mcp/docs/MCP_QUICKSTART.md)
- [EdgarTools Documentation](https://dgunning.github.io/edgartools/)
- [GitHub Issues](https://github.com/dgunning/edgartools/issues)


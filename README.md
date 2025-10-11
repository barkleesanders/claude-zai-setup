# Claude Code + z.ai + Context7 Setup

🚀 **One-command setup for Claude Code with z.ai API and Context7 MCP server**

## Quick Start

```bash
curl -fsSL https://raw.githubusercontent.com/yourusername/claude-zai-setup/main/setup.sh | bash
```

## What This Sets Up

- **Claude Code CLI** - Anthropic's official command-line interface
- **z.ai API integration** - Affordable alternative to direct Anthropic API
- **Context7 MCP server** - Search documentation and libraries automatically

## Prerequisites

- Node.js and npm installed
- GitHub CLI (gh) installed and authenticated
- Shell (zsh or bash)

## Manual Setup Steps

### 1. Get z.ai API Key

1. Visit **https://z.ai**
2. Sign up for an account
3. Purchase the **monthly coding plan** (currently \$3 with discount)
4. Copy your API key

### 2. Get Context7 API Key

1. Visit **https://context7.com**
2. Sign up for an account
3. Navigate to **MCP Server** section
4. Generate and copy your API key

### 3. Run Setup Script

```bash
# Clone this repository
git clone https://github.com/yourusername/claude-zai-setup.git
cd claude-zai-setup

# Make script executable and run
chmod +x setup.sh
./setup.sh
```

The script will:
- Install Claude Code CLI if not present
- Prompt for your API keys
- Configure environment variables in your shell profile
- Set up Context7 MCP server
- Test the installation

## Usage

After setup, you can use Claude Code in two ways:

### Interactive Mode
```bash
claude
```

### Single Prompt
```bash
claude prompt "Explain React hooks"
```

### With Context7 Documentation Search
Claude can now automatically search and include relevant documentation:
```bash
claude prompt "How do I implement form validation with React Hook Form?"
```

## Environment Variables

The script adds these to your shell profile (`~/.zshrc` or `~/.bashrc`):

```bash
# z.ai Anthropic configuration
export ANTHROPIC_BASE_URL=https://api.z.ai/api/anthropic
export ANTHROPIC_AUTH_TOKEN="your_zai_api_key"
```

## Verify Installation

```bash
# Check Claude CLI version
claude --version

# Check MCP server status
claude mcp list

# Test with a simple prompt
claude prompt "Hello, world!"
```

## Troubleshooting

### GitHub CLI Permissions
If you encounter workflow permission errors:

```bash
gh auth refresh --hostname github.com --scopes gist,read:org,repo,workflow
```

### MCP Server Issues
```bash
# Check MCP server health
claude mcp list

# Remove and re-add Context7 if needed
claude mcp remove context7
claude mcp add --transport http context7 https://mcp.context7.com/mcp --header "CONTEXT7_API_KEY: your_key"
```

### Shell Issues
If environment variables aren't loaded:
```bash
# Reload shell configuration
source ~/.zshrc  # or ~/.bashrc
```

## Cost Information

- **z.ai monthly coding plan**: ~\$3/month (discounted from regular price)
- **Context7**: Free tier available, paid plans for heavy usage
- **Claude Code**: Free CLI tool

## Security

- API keys are stored locally in your shell profile
- No keys are exposed in this repository
- Script validates API key formats before use
- Keys are not logged or transmitted anywhere

## Links

- [z.ai](https://z.ai) - Affordable AI API provider
- [Context7](https://context7.com) - Documentation search service
- [Claude Code Documentation](https://docs.claude.com/en/docs/claude-code)
- [GitHub App Setup](https://github.com/apps/claude)

## License

MIT License - feel free to use and modify for your needs.
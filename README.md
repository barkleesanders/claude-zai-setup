# AI CLI Setup Repository

🚀 **Complete setup for AI command-line interfaces with Context7 integration**

## Quick Start

### Option 1: Free with OpenAI Codex (Recommended)
```bash
curl -fsSL https://raw.githubusercontent.com/barkleesanders/claude-zai-setup/main/setup.sh | bash -s -- --cli codex
```

### Option 2: Free with Google Gemini CLI
```bash
curl -fsSL https://raw.githubusercontent.com/barkleesanders/claude-zai-setup/main/setup.sh | bash -s -- --cli gemini
```

### Option 3: Premium with Claude Code + z.ai (~$3/month)
```bash
curl -fsSL https://raw.githubusercontent.com/barkleesanders/claude-zai-setup/main/setup.sh | bash -s -- --cli claude
```

### Option 4: Desktop App with Conductor.build + Claude Code (~$3/month)
```bash
curl -fsSL https://raw.githubusercontent.com/barkleesanders/claude-zai-setup/main/setup.sh | bash -s -- --cli conductor
```

## What This Sets Up

Choose your preferred AI CLI:

### Free Options
- **OpenAI Codex CLI** - Free with OpenAI API key, excellent for coding tasks
- **Google Gemini CLI** - Free with Google AI API key, great for general assistance

### Premium Options
- **Claude Code CLI** - Anthropic's official command-line interface with z.ai API (~\$3/month)
- **Conductor.build** - Desktop app for managing multiple Claude Code instances with z.ai API (~\$3/month)

### Common Components
- **Context7 MCP server** - Search documentation and libraries automatically (free tier available)

## Prerequisites

- Node.js and npm installed
- GitHub CLI (gh) installed and authenticated
- Shell (zsh or bash)

## Manual Setup Instructions

You can set up each AI CLI manually or use free AI assistants to help with the process!

### Option 1: Free OpenAI Codex Setup (Recommended)

1. **Get OpenAI API Key:**
   - Visit **https://platform.openai.com/api-keys**
   - Create an API key
   - Add billing information (required)

2. **Install OpenAI Codex CLI:**
   ```bash
   npm install -g @openai/codex
   ```

3. **Configure Environment:**
   ```bash
   echo 'export OPENAI_API_KEY="your_openai_key"' >> ~/.zshrc
   source ~/.zshrc
   ```

4. **Test Setup:**
   ```bash
   codex "Hello, explain React hooks"
   ```

### Option 2: Free Google Gemini Setup

1. **Get Gemini API Key:**
   - Visit **https://makersuite.google.com/app/apikey**
   - Create an API key
   - Enable Gemini API in Google Cloud Console

2. **Install Gemini CLI:**
   ```bash
   npm install -g @google/generative-ai-cli
   ```

3. **Configure Environment:**
   ```bash
   echo 'export GEMINI_API_KEY="your_gemini_key"' >> ~/.zshrc
   source ~/.zshrc
   ```

4. **Test Setup:**
   ```bash
   gemini "Explain JavaScript promises"
   ```

### Option 3: Premium Claude Code + z.ai Setup (~$3/month)

1. **Get z.ai API Key:**
   - Visit **https://z.ai**
   - Sign up and purchase **monthly coding plan** (~\$3)
   - Copy your API key

2. **Install Claude Code CLI:**
   ```bash
   npm install -g @anthropic-ai/claude-code
   ```

3. **Configure Environment:**
   ```bash
   echo 'export ANTHROPIC_BASE_URL=https://api.z.ai/api/anthropic' >> ~/.zshrc
   echo 'export ANTHROPIC_AUTH_TOKEN="your_zai_key"' >> ~/.zshrc
   source ~/.zshrc
   ```

4. **Test Setup:**
   ```bash
   claude prompt "Explain microservices architecture"
   ```

### Option 4: Premium Conductor.build + Claude Code Setup (~$3/month)

1. **Install Conductor.build Desktop App:**
   - Visit **https://conductor.build**
   - Download and install the Mac desktop app
   - Launch the app from your Applications folder

2. **Get z.ai API Key:**
   - Visit **https://z.ai**
   - Sign up and purchase **monthly coding plan** (~\$3)
   - Copy your API key

3. **Install Claude Code CLI (required):**
   ```bash
   npm install -g @anthropic-ai/claude-code
   ```

4. **Configure Environment:**
   ```bash
   echo 'export ANTHROPIC_BASE_URL=https://api.z.ai/api/anthropic' >> ~/.zshrc
   echo 'export ANTHROPIC_AUTH_TOKEN="your_zai_key"' >> ~/.zshrc
   source ~/.zshrc
   ```

5. **Test Setup:**
   ```bash
   claude prompt "Hello, test connection"
   ```

6. **Use Conductor.build:**
   - Launch Conductor.build from Applications
   - Open your project repository
   - Create multiple Claude Code instances in parallel
   - Each instance gets an isolated git worktree

### Optional: Context7 Documentation Search (All CLIs)

1. **Get Context7 API Key:**
   - Visit **https://context7.com**
   - Sign up and navigate to **MCP Server** section
   - Generate API key

2. **Install Claude Code (if not already installed):**
   ```bash
   npm install -g @anthropic-ai/claude-code
   ```

3. **Configure Context7 MCP:**
   ```bash
   claude mcp add --transport http context7 https://mcp.context7.com/mcp --header "CONTEXT7_API_KEY: your_context7_key"
   ```

## 🤖 Get Help from Free AI Assistants

If you run into issues during setup, you can use free AI CLIs to help you:

### Using OpenAI Codex for Help
```bash
# Install Codex first
npm install -g @openai/codex

# Get help with setup issues
codex "I'm getting a permission denied error when running npm install -g, how can I fix this?"

# Debug environment variables
codex "Help me debug why my OPENAI_API_KEY isn't being loaded in my shell"

# Explain technical concepts
codex "What's the difference between ~/.zshrc and ~/.bashrc?"
```

### Using Google Gemini for Help
```bash
# Install Gemini first
npm install -g @google/generative-ai-cli

# Get troubleshooting assistance
gemini "My CLI tool isn't working after installation, what should I check?"

# Understand configuration
gemini "Explain how to properly set up environment variables in macOS"

# Get coding help
gemini "Show me how to create a simple shell script for managing API keys"
```

## Automated Setup Script

For automated setup, clone this repository and run the script:

```bash
# Clone this repository
git clone https://github.com/barkleesanders/claude-zai-setup.git
cd claude-zai-setup

# Make script executable and run with your preferred CLI
chmod +x setup.sh
./setup.sh --cli codex     # Free OpenAI setup
./setup.sh --cli gemini    # Free Google setup
./setup.sh --cli claude    # Premium Claude setup
./setup.sh --cli conductor # Desktop app setup
```

The script will:
- Install your chosen AI CLI if not present
- Prompt for API keys with validation
- Configure environment variables in your shell profile
- Set up Context7 MCP server (for Claude)
- Test the installation
- Provide assistance options if setup fails

## Usage

### Claude Code (z.ai Setup)
After setup, you can use Claude Code in two ways:

#### Interactive Mode
```bash
claude
```

#### Single Prompt
```bash
claude prompt "Explain React hooks"
```

#### With Context7 Documentation Search
Claude can now automatically search and include relevant documentation:
```bash
claude prompt "How do I implement form validation with React Hook Form?"
```

### OpenAI Codex (Free Setup)
```bash
codex "Explain React hooks"
codex "Help me debug this JavaScript code"
```

### Google Gemini (Free Setup)
```bash
gemini "Explain microservices architecture"
gemini "Show me how to optimize Python performance"
```

### Conductor.build (Desktop App)
```bash
# Launch Conductor.build from Applications folder
# Open your project repository
# Create multiple Claude Code instances for parallel work
# Each instance gets an isolated git worktree

# Use Claude CLI directly when needed:
claude prompt "Help me debug this issue"
```

## Environment Variables

The setup script adds these to your shell profile (`~/.zshrc` or `~/.bashrc`):

### For Claude Code + z.ai
```bash
# z.ai Anthropic configuration
export ANTHROPIC_BASE_URL=https://api.z.ai/api/anthropic
export ANTHROPIC_AUTH_TOKEN="your_zai_api_key"
```

### For OpenAI Codex
```bash
# OpenAI API configuration
export OPENAI_API_KEY="your_openai_api_key"
```

### For Google Gemini
```bash
# Gemini API configuration
export GEMINI_API_KEY="your_gemini_api_key"
```

### For Conductor.build + Claude Code
```bash
# z.ai Anthropic configuration (for Conductor.build)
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

### Conductor.build Authentication Issues
If Conductor.build shows "Your account does not have access to Claude Code":

```bash
# Make sure environment variables are loaded
source ~/.zshrc  # or ~/.bashrc

# Verify z.ai configuration
echo $ANTHROPIC_BASE_URL  # Should show: https://api.z.ai/api/anthropic
echo ${#ANTHROPIC_AUTH_TOKEN}  # Should show: 49

# Launch Conductor from terminal with environment loaded
open /Applications/Conductor.app

# Or restart your terminal and launch Conductor again
```

**Important:** Conductor.build needs to inherit the environment variables from your shell. Always start a new terminal or source your shell profile before launching Conductor.

### Shell Issues
If environment variables aren't loaded:
```bash
# Reload shell configuration
source ~/.zshrc  # or ~/.bashrc
```

## Cost Information

- **z.ai monthly coding plan**: ~\$3/month (discounted from regular price)
- **Conductor.build**: Free desktop app (requires z.ai subscription)
- **OpenAI API**: Pay-as-you-go (free tier available, then usage-based)
- **Google Gemini API**: Pay-as-you-go (generous free tier, then usage-based)
- **Context7**: Free tier available, paid plans for heavy usage
- **Claude Code**: Free CLI tool

## Security

- API keys are stored locally in your shell profile
- No keys are exposed in this repository
- Script validates API key formats before use
- Keys are not logged or transmitted anywhere

## Links

- [Conductor.build](https://conductor.build) - Desktop app for managing multiple Claude Code instances
- [z.ai](https://z.ai) - Affordable AI API provider
- [Context7](https://context7.com) - Documentation search service
- [Claude Code Documentation](https://docs.claude.com/en/docs/claude-code)
- [GitHub App Setup](https://github.com/apps/claude)
- [OpenAI Platform](https://platform.openai.com) - OpenAI API and Codex CLI
- [Google AI Studio](https://makersuite.google.com) - Gemini API access

## License

MIT License - feel free to use and modify for your needs.
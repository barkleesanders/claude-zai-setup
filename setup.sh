#!/bin/bash

# Claude Code + z.ai + Context7 Setup Script
# This script sets up Claude Code with z.ai API and Context7 MCP server

set -e

echo "🚀 Claude Code + z.ai + Context7 Setup"
echo "======================================"
echo

# Function to validate API key format
validate_zai_key() {
    if [[ ! "$1" =~ ^[a-f0-9]{32}\.[a-zA-Z0-9]{17}$ ]]; then
        echo "❌ Invalid z.ai API key format"
        echo "Expected format: 32-character hex + 17-character string"
        return 1
    fi
    return 0
}

validate_context7_key() {
    if [[ ! "$1" =~ ^ctx7sk-[a-f0-9-]{36}$ ]]; then
        echo "❌ Invalid Context7 API key format"
        echo "Expected format: ctx7sk- followed by 36 hex/dash characters"
        return 1
    fi
    return 0
}

# Check if Claude Code is installed
if ! command -v claude &> /dev/null; then
    echo "📦 Installing Claude Code..."
    npm install -g @anthropic-ai/claude-code
else
    echo "✅ Claude Code already installed"
fi

# Get z.ai API key
echo
echo "🔑 z.ai Setup"
echo "1. Go to: https://z.ai"
echo "2. Sign up and purchase the monthly coding plan (\$3 discount available)"
echo "3. Copy your API key"
echo
read -p "Enter your z.ai API key: " ZAI_API_KEY

if ! validate_zai_key "$ZAI_API_KEY"; then
    echo "Please check your API key and try again."
    exit 1
fi

# Configure z.ai in shell profile
echo
echo "⚙️  Configuring z.ai API..."
SHELL_PROFILE="$HOME/.zshrc"
if [[ "$SHELL" == *"bash"* ]]; then
    SHELL_PROFILE="$HOME/.bashrc"
fi

# Remove existing z.ai config if present
sed -i.tmp '/# z.ai Anthropic configuration/,/^$/d' "$SHELL_PROFILE" 2>/dev/null || true

# Add new configuration
cat >> "$SHELL_PROFILE" << EOF

# z.ai Anthropic configuration
export ANTHROPIC_BASE_URL=https://api.z.ai/api/anthropic
export ANTHROPIC_AUTH_TOKEN="$ZAI_API_KEY"
EOF

# Remove temp file
rm -f "${SHELL_PROFILE}.tmp"

# Apply to current session
export ANTHROPIC_BASE_URL=https://api.z.ai/api/anthropic
export ANTHROPIC_AUTH_TOKEN="$ZAI_API_KEY"

echo "✅ z.ai configured in $SHELL_PROFILE"

# Get Context7 API key
echo
echo "📚 Context7 Setup"
echo "1. Go to: https://context7.com"
echo "2. Sign up and navigate to MCP Server section"
echo "3. Generate your API key"
echo
read -p "Enter your Context7 API key: " CONTEXT7_API_KEY

if ! validate_context7_key "$CONTEXT7_API_KEY"; then
    echo "Please check your Context7 API key and try again."
    exit 1
fi

# Configure Context7 MCP server
echo
echo "🔧 Configuring Context7 MCP server..."
claude mcp add --transport http context7 https://mcp.context7.com/mcp --header "CONTEXT7_API_KEY: $CONTEXT7_API_KEY"

echo "✅ Context7 MCP server configured"

# Test setup
echo
echo "🧪 Testing setup..."
if claude --version &> /dev/null; then
    echo "✅ Claude Code CLI working"
else
    echo "❌ Claude Code CLI test failed"
    exit 1
fi

if claude mcp list | grep -q "context7.*✓ Connected"; then
    echo "✅ Context7 MCP server connected"
else
    echo "❌ Context7 MCP server connection failed"
    exit 1
fi

echo
echo "🎉 Setup complete!"
echo
echo "Next steps:"
echo "1. Start a new terminal or run: source $SHELL_PROFILE"
echo "2. Use Claude Code with: claude"
echo "3. Or single prompts with: claude prompt \"your message\""
echo
echo "📖 For Context7 usage, Claude can now search documentation automatically!"
echo
echo "🔗 Useful links:"
echo "- z.ai: https://z.ai"
echo "- Context7: https://context7.com"
echo "- Claude Code docs: https://docs.claude.com/en/docs/claude-code"
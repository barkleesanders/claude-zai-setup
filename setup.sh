#!/bin/bash

# AI CLI Setup Script - Supports multiple AI command-line interfaces
# This script sets up your preferred AI CLI with Context7 MCP server

set -e

# Default CLI option
CLI_TYPE="claude"

# Parse command line arguments
while [[ $# -gt 0 ]]; do
    case $1 in
        --cli)
            CLI_TYPE="$2"
            shift 2
            ;;
        -h|--help)
            echo "Usage: $0 [--cli claude|codex|gemini]"
            echo ""
            echo "AI CLI Setup Options:"
            echo "  claude  - Claude Code + z.ai API (~\$3/month, premium)"
            echo "  codex  - OpenAI Codex CLI (free with OpenAI API key)"
            echo "  gemini - Google Gemini CLI (free with Google AI API key)"
            echo ""
            echo "Examples:"
            echo "  $0 --cli claude   # Premium Claude setup"
            echo "  $0 --cli codex    # Free OpenAI setup"
            echo "  $0 --cli gemini   # Free Google setup"
            exit 0
            ;;
        *)
            echo "Unknown option: $1"
            echo "Use --help for usage information"
            exit 1
            ;;
    esac
done

echo "🚀 AI CLI Setup Script"
echo "====================="
echo "Selected CLI: $CLI_TYPE"
echo

# Function to validate API key formats
validate_zai_key() {
    if [[ ! "$1" =~ ^[a-f0-9]{32}\.[a-zA-Z0-9]{17}$ ]]; then
        echo "❌ Invalid z.ai API key format"
        echo "Expected format: 32-character hex + 17-character string"
        return 1
    fi
    return 0
}

validate_openai_key() {
    if [[ ! "$1" =~ ^sk-[a-zA-Z0-9]{48}$ ]]; then
        echo "❌ Invalid OpenAI API key format"
        echo "Expected format: sk- followed by 48 characters"
        return 1
    fi
    return 0
}

validate_gemini_key() {
    if [[ ${#1} -lt 20 ]]; then
        echo "❌ Invalid Gemini API key format"
        echo "Expected format: AIzaSy followed by characters (minimum 39 total)"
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

# Setup Context7 (common for all CLIs)
setup_context7() {
    echo
    echo "📚 Context7 Setup"
    echo "1. Go to: https://context7.com"
    echo "2. Sign up and navigate to MCP Server section"
    echo "3. Generate your API key"
    echo
    read -p "Enter your Context7 API key (or press Enter to skip): " CONTEXT7_API_KEY

    if [[ -n "$CONTEXT7_API_KEY" ]]; then
        if ! validate_context7_key "$CONTEXT7_API_KEY"; then
            echo "Please check your Context7 API key and try again."
            exit 1
        fi

        echo "🔧 Configuring Context7 MCP server..."
        case $CLI_TYPE in
            claude)
                claude mcp add --transport http context7 https://mcp.context7.com/mcp --header "CONTEXT7_API_KEY: $CONTEXT7_API_KEY"
                ;;
            codex)
                echo "⚠️  Context7 integration requires Claude Code CLI"
                echo "   To use Context7 with Codex, install Claude Code separately:"
                echo "   npm install -g @anthropic-ai/claude-code"
                echo "   claude mcp add --transport http context7 https://mcp.context7.com/mcp --header \"CONTEXT7_API_KEY: $CONTEXT7_API_KEY\""
                ;;
            gemini)
                echo "⚠️  Context7 integration requires Claude Code CLI"
                echo "   To use Context7 with Gemini, install Claude Code separately:"
                echo "   npm install -g @anthropic-ai/claude-code"
                echo "   claude mcp add --transport http context7 https://mcp.context7.com/mcp --header \"CONTEXT7_API_KEY: $CONTEXT7_API_KEY\""
                ;;
        esac
        echo "✅ Context7 MCP server configured"
    else
        echo "⏭️  Skipping Context7 setup"
    fi
}

# CLI-specific setup functions
setup_claude() {
    echo "🔑 Claude Code + z.ai Setup"
    echo "1. Go to: https://z.ai"
    echo "2. Sign up and purchase the monthly coding plan (~\$3)"
    echo "3. Copy your API key"
    echo
    read -p "Enter your z.ai API key: " ZAI_API_KEY

    if ! validate_zai_key "$ZAI_API_KEY"; then
        echo "Please check your API key and try again."
        exit 1
    fi

    # Check if Claude Code is installed
    if ! command -v claude &> /dev/null; then
        echo "📦 Installing Claude Code..."
        npm install -g @anthropic-ai/claude-code
    else
        echo "✅ Claude Code already installed"
    fi

    # Configure z.ai in shell profile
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
}

setup_codex() {
    echo "🔑 OpenAI Codex Setup"
    echo "1. Go to: https://platform.openai.com/api-keys"
    echo "2. Create or copy your API key"
    echo "3. Add billing information (required for API access)"
    echo
    read -p "Enter your OpenAI API key: " OPENAI_API_KEY

    if ! validate_openai_key "$OPENAI_API_KEY"; then
        echo "Please check your API key and try again."
        exit 1
    fi

    # Check if Codex CLI is installed
    if ! command -v codex &> /dev/null; then
        echo "📦 Installing OpenAI Codex CLI..."
        npm install -g @openai/codex
    else
        echo "✅ OpenAI Codex already installed"
    fi

    # Configure OpenAI API in shell profile
    echo "⚙️  Configuring OpenAI API..."
    SHELL_PROFILE="$HOME/.zshrc"
    if [[ "$SHELL" == *"bash"* ]]; then
        SHELL_PROFILE="$HOME/.bashrc"
    fi

    # Remove existing OpenAI config if present
    sed -i.tmp '/# OpenAI API configuration/,/^$/d' "$SHELL_PROFILE" 2>/dev/null || true

    # Add new configuration
    cat >> "$SHELL_PROFILE" << EOF

# OpenAI API configuration
export OPENAI_API_KEY="$OPENAI_API_KEY"
EOF

    # Remove temp file
    rm -f "${SHELL_PROFILE}.tmp"

    # Apply to current session
    export OPENAI_API_KEY="$OPENAI_API_KEY"

    echo "✅ OpenAI API configured in $SHELL_PROFILE"
}

setup_gemini() {
    echo "🔑 Google Gemini Setup"
    echo "1. Go to: https://makersuite.google.com/app/apikey"
    echo "2. Create or copy your API key"
    echo "3. Enable the Gemini API in Google Cloud Console"
    echo
    read -p "Enter your Gemini API key: " GEMINI_API_KEY

    if ! validate_gemini_key "$GEMINI_API_KEY"; then
        echo "Please check your API key and try again."
        exit 1
    fi

    # Install Google AI CLI if not present
    if ! command -v gemini &> /dev/null; then
        echo "📦 Installing Gemini CLI..."
        npm install -g @google/generative-ai-cli
    else
        echo "✅ Gemini CLI already installed"
    fi

    # Configure Gemini API in shell profile
    echo "⚙️  Configuring Gemini API..."
    SHELL_PROFILE="$HOME/.zshrc"
    if [[ "$SHELL" == *"bash"* ]]; then
        SHELL_PROFILE="$HOME/.bashrc"
    fi

    # Remove existing Gemini config if present
    sed -i.tmp '/# Gemini API configuration/,/^$/d' "$SHELL_PROFILE" 2>/dev/null || true

    # Add new configuration
    cat >> "$SHELL_PROFILE" << EOF

# Gemini API configuration
export GEMINI_API_KEY="$GEMINI_API_KEY"
EOF

    # Remove temp file
    rm -f "${SHELL_PROFILE}.tmp"

    # Apply to current session
    export GEMINI_API_KEY="$GEMINI_API_KEY"

    echo "✅ Gemini API configured in $SHELL_PROFILE"
}

# Main setup logic
case $CLI_TYPE in
    claude)
        setup_claude
        setup_context7
        ;;
    codex)
        setup_codex
        setup_context7
        ;;
    gemini)
        setup_gemini
        setup_context7
        ;;
    *)
        echo "❌ Unsupported CLI type: $CLI_TYPE"
        echo "Supported options: claude, codex, gemini"
        exit 1
        ;;
esac

# Test setup
echo
echo "🧪 Testing setup..."

case $CLI_TYPE in
    claude)
        if claude --version &> /dev/null; then
            echo "✅ Claude Code CLI working"
        else
            echo "❌ Claude Code CLI test failed"
            exit 1
        fi
        if claude mcp list | grep -q "context7.*✓ Connected" 2>/dev/null; then
            echo "✅ Context7 MCP server connected"
        fi
        ;;
    codex)
        if codex --version &> /dev/null; then
            echo "✅ OpenAI Codex CLI working"
        else
            echo "❌ OpenAI Codex CLI test failed"
            exit 1
        fi
        ;;
    gemini)
        if command -v gemini &> /dev/null; then
            echo "✅ Gemini CLI working"
        else
            echo "❌ Gemini CLI test failed"
            exit 1
        fi
        ;;
esac

echo
echo "🎉 Setup complete!"
echo
echo "Next steps:"
echo "1. Start a new terminal or run: source $SHELL_PROFILE"
echo

case $CLI_TYPE in
    claude)
        echo "2. Use Claude Code with: claude"
        echo "3. Or single prompts with: claude prompt \"your message\""
        ;;
    codex)
        echo "2. Use OpenAI Codex with: codex"
        echo "3. Or single prompts with: codex \"your message\""
        ;;
    gemini)
        echo "2. Use Gemini with: gemini"
        echo "3. Or single prompts with: gemini \"your message\""
        ;;
esac

echo
echo "🤖 Setup Assistance:"
echo "If you need help with this setup, you can use free AI CLIs to assist:"
echo
echo "• Install OpenAI Codex (free): npm install -g @openai/codex"
echo "• Use: codex \"help me debug my shell configuration\""
echo
echo "• Install Google AI CLI (free): npm install -g @google/generative-ai-cli"
echo "• Use: gemini \"explain how to fix environment variables\""
echo
echo "📖 Context7 Documentation Search:"
if [[ "$CLI_TYPE" == "claude" && -n "$CONTEXT7_API_KEY" ]]; then
    echo "Claude can now automatically search documentation for you!"
else
    echo "To enable Context7 documentation search, install Claude Code:"
    echo "npm install -g @anthropic-ai/claude-code"
    echo "claude mcp add --transport http context7 https://mcp.context7.com/mcp --header \"CONTEXT7_API_KEY: your_key\""
fi
echo
echo "🔗 Useful links:"
echo "- This repository: https://github.com/barkleesanders/claude-zai-setup"
echo "- OpenAI Platform: https://platform.openai.com"
echo "- Google AI Studio: https://makersuite.google.com"
echo "- z.ai (premium): https://z.ai"
echo "- Context7: https://context7.com"
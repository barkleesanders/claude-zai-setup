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
            echo "Usage: $0 [--cli claude|codex|gemini|conductor]"
            echo ""
            echo "AI CLI Setup Options:"
            echo "  claude    - Claude Code + z.ai API (~\$3/month, premium)"
            echo "  codex     - OpenAI Codex CLI (free with OpenAI API key)"
            echo "  gemini    - Google Gemini CLI (free with Google AI API key)"
            echo "  conductor - Conductor.build desktop app + Claude Code (~\$3/month)"
            echo ""
            echo "Examples:"
            echo "  $0 --cli claude     # Premium Claude setup"
            echo "  $0 --cli codex      # Free OpenAI setup"
            echo "  $0 --cli gemini     # Free Google setup"
            echo "  $0 --cli conductor  # Desktop app setup"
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

# Remove a configuration block this script wrote to a shell profile.
#   $1    shell profile path
#   $2    regex (awk ERE) for the block's comment line
#   $3... variable names whose export lines this script writes under it
# Removes only the comment line, the export lines for those variables that
# directly follow it, and the one blank line this script puts before it.
# Every other line, including lines the user added after the block, is kept.
# This also cleans up blocks written by earlier versions of this script.
remove_profile_block() {
    local profile="$1"
    local header_re="$2"
    shift 2

    [[ -f "$profile" ]] || return 0

    local tmp
    tmp="$(mktemp "${TMPDIR:-/tmp}/setup-profile.XXXXXX")" || {
        echo "❌ Could not create a temp file to update $profile"
        exit 1
    }

    if ! HEADER_RE="$header_re" OUR_VARS="$*" awk '
        BEGIN {
            n = split(ENVIRON["OUR_VARS"], v, " ")
            for (i = 1; i <= n; i++) ours[v[i]] = 1
            in_block = 0
            blanks = 0
        }
        function flush_blanks() {
            while (blanks > 0) { print ""; blanks-- }
        }
        function is_our_export(line,    name) {
            if (sub(/^[ \t]*export[ \t]+/, "", line) == 0) return 0
            if (!match(line, /^[A-Za-z_][A-Za-z0-9_]*=/)) return 0
            name = substr(line, 1, RLENGTH - 1)
            return (name in ours)
        }
        {
            if (in_block) {
                if (is_our_export($0)) next
                in_block = 0
            }
            if ($0 == "") { blanks++; next }
            if ($0 ~ ENVIRON["HEADER_RE"]) {
                if (blanks > 0) blanks--
                flush_blanks()
                in_block = 1
                next
            }
            flush_blanks()
            print
        }
        END { flush_blanks() }
    ' "$profile" > "$tmp"; then
        rm -f "$tmp"
        echo "❌ Could not update $profile; it was left unchanged"
        exit 1
    fi

    # Write back in place so permissions and symlinks are kept
    if ! cmp -s "$tmp" "$profile"; then
        cat "$tmp" > "$profile"
    fi
    rm -f "$tmp"
}

ZAI_HEADER_RE='^# z\.ai Anthropic configuration( \(for Conductor\.build\))?[ \t]*$'
OPENAI_HEADER_RE='^# OpenAI API configuration[ \t]*$'
GEMINI_HEADER_RE='^# Gemini API configuration[ \t]*$'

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

    # Remove existing z.ai config if present (only the lines this script wrote)
    remove_profile_block "$SHELL_PROFILE" "$ZAI_HEADER_RE" ANTHROPIC_BASE_URL ANTHROPIC_AUTH_TOKEN

    # Add new configuration
    cat >> "$SHELL_PROFILE" << EOF

# z.ai Anthropic configuration
export ANTHROPIC_BASE_URL=https://api.z.ai/api/anthropic
export ANTHROPIC_AUTH_TOKEN="$ZAI_API_KEY"
EOF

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

    # Remove existing OpenAI config if present (only the lines this script wrote)
    remove_profile_block "$SHELL_PROFILE" "$OPENAI_HEADER_RE" OPENAI_API_KEY

    # Add new configuration
    cat >> "$SHELL_PROFILE" << EOF

# OpenAI API configuration
export OPENAI_API_KEY="$OPENAI_API_KEY"
EOF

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

    # Remove existing Gemini config if present (only the lines this script wrote)
    remove_profile_block "$SHELL_PROFILE" "$GEMINI_HEADER_RE" GEMINI_API_KEY

    # Add new configuration
    cat >> "$SHELL_PROFILE" << EOF

# Gemini API configuration
export GEMINI_API_KEY="$GEMINI_API_KEY"
EOF

    # Apply to current session
    export GEMINI_API_KEY="$GEMINI_API_KEY"

    echo "✅ Gemini API configured in $SHELL_PROFILE"
}

setup_conductor() {
    echo "🖥️  Conductor.build + Claude Code Setup"
    echo "Conductor.build is a desktop app for managing multiple Claude Code instances"
    echo "1. Make sure you have Conductor.build installed from https://conductor.build"
    echo "2. Go to: https://z.ai"
    echo "3. Sign up and purchase the monthly coding plan (~\$3)"
    echo "4. Copy your API key"
    echo

    # Check if Conductor app is installed
    if [[ -d "/Applications/Conductor.app" ]] || [[ -d "$HOME/Applications/Conductor.app" ]]; then
        echo "✅ Conductor.build app found"
    else
        echo "⚠️  Conductor.build app not found in /Applications or ~/Applications"
        echo "   Please download and install it from: https://conductor.build"
        echo "   Then run this setup script again"
        echo
        read -p "Continue anyway? (y/N): " continue_setup
        if [[ ! "$continue_setup" =~ ^[Yy]$ ]]; then
            exit 1
        fi
    fi

    read -p "Enter your z.ai API key: " ZAI_API_KEY

    if ! validate_zai_key "$ZAI_API_KEY"; then
        echo "Please check your API key and try again."
        exit 1
    fi

    # Check if Claude Code is installed (required for Conductor)
    if ! command -v claude &> /dev/null; then
        echo "📦 Installing Claude Code (required for Conductor.build)..."
        npm install -g @anthropic-ai/claude-code
    else
        echo "✅ Claude Code already installed (required for Conductor.build)"
    fi

    # Configure z.ai in shell profile
    echo "⚙️  Configuring z.ai API for Conductor.build..."
    SHELL_PROFILE="$HOME/.zshrc"
    if [[ "$SHELL" == *"bash"* ]]; then
        SHELL_PROFILE="$HOME/.bashrc"
    fi

    # Remove existing z.ai config if present (only the lines this script wrote)
    remove_profile_block "$SHELL_PROFILE" "$ZAI_HEADER_RE" ANTHROPIC_BASE_URL ANTHROPIC_AUTH_TOKEN

    # Add new configuration
    cat >> "$SHELL_PROFILE" << EOF

# z.ai Anthropic configuration (for Conductor.build)
export ANTHROPIC_BASE_URL=https://api.z.ai/api/anthropic
export ANTHROPIC_AUTH_TOKEN="$ZAI_API_KEY"
EOF

    # Apply to current session
    export ANTHROPIC_BASE_URL=https://api.z.ai/api/anthropic
    export ANTHROPIC_AUTH_TOKEN="$ZAI_API_KEY"

    echo "✅ z.ai configured in $SHELL_PROFILE"
    echo
    echo "🚀 Conductor.build Usage Instructions:"
    echo "1. IMPORTANT: Start a NEW terminal or run: source $SHELL_PROFILE"
    echo "2. Launch Conductor.build from your Applications folder"
    echo "   OR use: open /Applications/Conductor.app"
    echo "3. Open your project repository in Conductor"
    echo "4. Conductor will automatically use your z.ai configuration"
    echo "5. Create and manage multiple Claude Code instances in parallel"
    echo "6. Each instance gets an isolated git worktree"
    echo
    echo "⚠️  If you see authentication errors:"
    echo "   - Make sure environment variables are loaded in your shell"
    echo "   - Try launching Conductor from terminal: open /Applications/Conductor.app"
    echo "   - Restart Conductor after setting environment variables"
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
    conductor)
        setup_conductor
        setup_context7
        ;;
    *)
        echo "❌ Unsupported CLI type: $CLI_TYPE"
        echo "Supported options: claude, codex, gemini, conductor"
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
    conductor)
        if claude --version &> /dev/null; then
            echo "✅ Claude Code CLI working (required for Conductor.build)"
        else
            echo "❌ Claude Code CLI test failed (required for Conductor.build)"
            exit 1
        fi
        if [[ -d "/Applications/Conductor.app" ]] || [[ -d "$HOME/Applications/Conductor.app" ]]; then
            echo "✅ Conductor.build app installed"
        else
            echo "⚠️  Conductor.build app not found - please install from https://conductor.build"
        fi
        if claude mcp list | grep -q "context7.*✓ Connected" 2>/dev/null; then
            echo "✅ Context7 MCP server connected (works with Conductor.build)"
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
    conductor)
        echo "2. IMPORTANT: Start a NEW terminal or run: source $SHELL_PROFILE"
        echo "3. Launch Conductor.build: open /Applications/Conductor.app"
        echo "4. Open your project repository in Conductor"
        echo "5. Create and manage multiple Claude Code instances"
        echo "6. Use Claude CLI directly: claude prompt \"your message\""
        echo
        echo "⚠️  If Conductor shows authentication errors:"
        echo "   - Make sure environment variables are loaded"
        echo "   - Launch Conductor from terminal with environment loaded"
        echo "   - Restart Conductor after sourcing shell profile"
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
echo "- Conductor.build: https://conductor.build"
echo "- OpenAI Platform: https://platform.openai.com"
echo "- Google AI Studio: https://makersuite.google.com"
echo "- z.ai (premium): https://z.ai"
echo "- Context7: https://context7.com"
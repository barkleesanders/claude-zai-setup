#!/bin/bash
#
# Tests for how setup.sh edits the user's shell profile.
#
# Every run uses a throwaway HOME under a temp directory and stub
# claude/codex/gemini/npm commands, so the real home directory, the real
# shell profiles and the network are never touched.
#
# Usage: bash tests/test_profile.sh
# Set SETUP_SH to test another copy of the script.

set -u

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SETUP_SH="${SETUP_SH:-$REPO_ROOT/setup.sh}"

SANDBOX="$(mktemp -d "${TMPDIR:-/tmp}/setup-profile-test.XXXXXX")"
trap 'rm -rf "$SANDBOX"' EXIT

STUB_BIN="$SANDBOX/bin"
mkdir -p "$STUB_BIN"

# Stub CLIs: answer the calls setup.sh makes, without doing anything real.
cat > "$STUB_BIN/claude" << 'EOF'
#!/bin/bash
case "$1" in
    --version) echo "claude 0.0.0-stub" ;;
    mcp) [[ "$2" == "list" ]] && echo "context7: https://mcp.context7.com/mcp (HTTP) - ✓ Connected" ;;
esac
exit 0
EOF
cat > "$STUB_BIN/codex" << 'EOF'
#!/bin/bash
echo "codex 0.0.0-stub"
EOF
cat > "$STUB_BIN/gemini" << 'EOF'
#!/bin/bash
echo "gemini 0.0.0-stub"
EOF
cat > "$STUB_BIN/npm" << 'EOF'
#!/bin/bash
echo "npm stub: $*" >> "$HOME/npm-calls.log"
EOF
chmod +x "$STUB_BIN"/*

ZAI_KEY="0123456789abcdef0123456789abcdef.ABCDEFGHIJKLMNOPQ"
ZAI_KEY2="fedcba9876543210fedcba9876543210.QPONMLKJIHGFEDCBA"
OPENAI_KEY="sk-$(printf 'a%.0s' {1..48})"
GEMINI_KEY="AIzaSy$(printf 'b%.0s' {1..33})"

PASS=0
FAIL=0
CURRENT=""

pass() { PASS=$((PASS + 1)); }
fail() {
    FAIL=$((FAIL + 1))
    echo "  FAIL [$CURRENT]: $1"
}

# A fresh fake HOME for one test case
new_home() {
    TEST_HOME="$(mktemp -d "$SANDBOX/home.XXXXXX")"
    # Lets the conductor run skip the "app not found" prompt
    mkdir -p "$TEST_HOME/Applications/Conductor.app"
}

# run_setup CLI SHELL [ZAI_KEY]
# Runs setup.sh with a clean environment pointed at TEST_HOME.
run_setup() {
    local cli="$1" shell="$2" zai="${3:-$ZAI_KEY}" input
    case "$cli" in
        claude|conductor) input="$zai"$'\n\n' ;;
        codex) input="$OPENAI_KEY"$'\n\n' ;;
        gemini) input="$GEMINI_KEY"$'\n\n' ;;
    esac
    case "$TEST_HOME" in
        "$SANDBOX"/*) ;;
        *) echo "refusing to run: HOME is not inside the test sandbox"; exit 2 ;;
    esac
    env -i HOME="$TEST_HOME" SHELL="$shell" PATH="$STUB_BIN:/usr/bin:/bin" \
        TMPDIR="$SANDBOX" TERM=dumb \
        bash "$SETUP_SH" --cli "$cli" <<< "$input" > "$TEST_HOME/setup.log" 2>&1
    local status=$?
    if [[ $status -ne 0 ]]; then
        fail "setup.sh --cli $cli exited with $status"
        sed 's/^/    | /' "$TEST_HOME/setup.log"
    fi
}

# count_lines FILE EXACT_LINE
count_lines() {
    grep -cxF -- "$2" "$1" 2>/dev/null || true
}

assert_count() {
    local file="$1" line="$2" want="$3" got
    got="$(count_lines "$file" "$line")"
    if [[ "$got" == "$want" ]]; then pass; else fail "expected $want x '$line' in $(basename "$file"), found $got"; fi
}

assert_same() {
    if cmp -s "$1" "$2"; then pass; else
        fail "$3"
        diff "$1" "$2" | sed 's/^/    | /'
    fi
}

# Longest run of consecutive blank lines in a file
max_blank_run() {
    awk '$0 == "" { run++; if (run > max) max = run; next } { run = 0 } END { print max + 0 }' "$1"
}

no_leftover_files() {
    local leftovers
    leftovers="$(find "$TEST_HOME" "$SANDBOX" -maxdepth 1 \( -name '*.tmp' -o -name 'setup-profile.*' \) 2>/dev/null)"
    if [[ -z "$leftovers" ]]; then pass; else fail "temp files left behind: $leftovers"; fi
}

header_for() {
    case "$1" in
        claude) echo "# z.ai Anthropic configuration" ;;
        conductor) echo "# z.ai Anthropic configuration (for Conductor.build)" ;;
        codex) echo "# OpenAI API configuration" ;;
        gemini) echo "# Gemini API configuration" ;;
    esac
}

exports_for() {
    case "$1" in
        claude|conductor)
            echo "export ANTHROPIC_BASE_URL=https://api.z.ai/api/anthropic"
            echo "export ANTHROPIC_AUTH_TOKEN=\"$ZAI_KEY\""
            ;;
        codex) echo "export OPENAI_API_KEY=\"$OPENAI_KEY\"" ;;
        gemini) echo "export GEMINI_API_KEY=\"$GEMINI_KEY\"" ;;
    esac
}

USER_PATH_LINE='export PATH="$HOME/mytools:$PATH"'
USER_ALIAS_LINE='alias deploy=make'

# 1. The reported bug, for every setup function: lines the user adds after
#    the block survive a re-run, and re-runs leave the file stable.
for cli in claude codex gemini conductor; do
    CURRENT="re-run keeps user lines ($cli)"
    new_home
    profile="$TEST_HOME/.bashrc"
    printf '# my settings\nexport EDITOR=vim\n' > "$profile"

    run_setup "$cli" /bin/bash
    printf '%s\n%s\n' "$USER_PATH_LINE" "$USER_ALIAS_LINE" >> "$profile"
    run_setup "$cli" /bin/bash

    assert_count "$profile" "# my settings" 1
    assert_count "$profile" "export EDITOR=vim" 1
    assert_count "$profile" "$USER_PATH_LINE" 1
    assert_count "$profile" "$USER_ALIAS_LINE" 1
    assert_count "$profile" "$(header_for "$cli")" 1
    while IFS= read -r line; do
        assert_count "$profile" "$line" 1
    done < <(exports_for "$cli")

    cp "$profile" "$SANDBOX/after-second-run"
    run_setup "$cli" /bin/bash
    run_setup "$cli" /bin/bash
    assert_same "$SANDBOX/after-second-run" "$profile" "profile changed on later re-runs"
    run="$(max_blank_run "$profile")"
    if [[ "$run" -le 1 ]]; then pass; else fail "blank lines piled up ($run in a row)"; fi
    no_leftover_files
done

# 2. A re-run with a new key replaces the old one
CURRENT="new key replaces old key"
new_home
profile="$TEST_HOME/.bashrc"
run_setup claude /bin/bash "$ZAI_KEY"
run_setup claude /bin/bash "$ZAI_KEY2"
assert_count "$profile" "export ANTHROPIC_AUTH_TOKEN=\"$ZAI_KEY\"" 0
assert_count "$profile" "export ANTHROPIC_AUTH_TOKEN=\"$ZAI_KEY2\"" 1
assert_count "$profile" "export ANTHROPIC_BASE_URL=https://api.z.ai/api/anthropic" 1

# 3. Blocks installed by the old script are cleaned up the same way,
#    including the Conductor variant, and other tools' blocks are left alone.
CURRENT="old installed blocks"
new_home
profile="$TEST_HOME/.bashrc"
cat > "$profile" << EOF
# my settings
export EDITOR=vim

# z.ai Anthropic configuration
export ANTHROPIC_BASE_URL=https://api.z.ai/api/anthropic
export ANTHROPIC_AUTH_TOKEN="old-key-1"
$USER_PATH_LINE

# OpenAI API configuration
export OPENAI_API_KEY="$OPENAI_KEY"

# z.ai Anthropic configuration (for Conductor.build)
export ANTHROPIC_BASE_URL=https://api.z.ai/api/anthropic
export ANTHROPIC_AUTH_TOKEN="old-key-2"
$USER_ALIAS_LINE
EOF
run_setup claude /bin/bash
assert_count "$profile" "export EDITOR=vim" 1
assert_count "$profile" "$USER_PATH_LINE" 1
assert_count "$profile" "$USER_ALIAS_LINE" 1
assert_count "$profile" 'export ANTHROPIC_AUTH_TOKEN="old-key-1"' 0
assert_count "$profile" 'export ANTHROPIC_AUTH_TOKEN="old-key-2"' 0
assert_count "$profile" "# z.ai Anthropic configuration (for Conductor.build)" 0
assert_count "$profile" "# z.ai Anthropic configuration" 1
assert_count "$profile" "export ANTHROPIC_BASE_URL=https://api.z.ai/api/anthropic" 1
assert_count "$profile" "export ANTHROPIC_AUTH_TOKEN=\"$ZAI_KEY\"" 1
assert_count "$profile" "# OpenAI API configuration" 1
assert_count "$profile" "export OPENAI_API_KEY=\"$OPENAI_KEY\"" 1
run="$(max_blank_run "$profile")"
if [[ "$run" -le 1 ]]; then pass; else fail "blank lines piled up ($run in a row)"; fi

# 4. The user's own exports of the same variable, and look-alike comments,
#    outside a block this script wrote, are kept.
CURRENT="user's own exports and comments"
new_home
profile="$TEST_HOME/.bashrc"
cat > "$profile" << 'EOF'
export OPENAI_API_KEY="my-own-key"
# OpenAI API configuration notes: rotate monthly
export GEMINI_API_KEY="my-gemini-key"
EOF
run_setup codex /bin/bash
run_setup gemini /bin/bash
run_setup codex /bin/bash
assert_count "$profile" 'export OPENAI_API_KEY="my-own-key"' 1
assert_count "$profile" "# OpenAI API configuration notes: rotate monthly" 1
assert_count "$profile" 'export GEMINI_API_KEY="my-gemini-key"' 1
assert_count "$profile" "# OpenAI API configuration" 1
assert_count "$profile" "# Gemini API configuration" 1

# 5. Non-bash shells write to ~/.zshrc and leave ~/.bashrc alone
CURRENT="zsh profile"
new_home
printf 'echo bash\n' > "$TEST_HOME/.bashrc"
printf 'echo zsh\n' > "$TEST_HOME/.zshrc"
run_setup claude /bin/zsh
printf '%s\n' "$USER_ALIAS_LINE" >> "$TEST_HOME/.zshrc"
run_setup claude /bin/zsh
assert_count "$TEST_HOME/.zshrc" "echo zsh" 1
assert_count "$TEST_HOME/.zshrc" "$USER_ALIAS_LINE" 1
assert_count "$TEST_HOME/.zshrc" "# z.ai Anthropic configuration" 1
printf 'echo bash\n' > "$SANDBOX/expected-bashrc"
assert_same "$SANDBOX/expected-bashrc" "$TEST_HOME/.bashrc" "~/.bashrc changed on a zsh run"

# 6. A missing profile is created; a symlinked profile stays a symlink
CURRENT="missing and symlinked profiles"
new_home
run_setup gemini /bin/bash
assert_count "$TEST_HOME/.bashrc" "# Gemini API configuration" 1
new_home
mkdir -p "$TEST_HOME/dotfiles"
printf '%s\n' "$USER_ALIAS_LINE" > "$TEST_HOME/dotfiles/bashrc"
ln -s "$TEST_HOME/dotfiles/bashrc" "$TEST_HOME/.bashrc"
run_setup gemini /bin/bash
run_setup gemini /bin/bash
if [[ -L "$TEST_HOME/.bashrc" ]]; then pass; else fail "~/.bashrc is no longer a symlink"; fi
assert_count "$TEST_HOME/dotfiles/bashrc" "$USER_ALIAS_LINE" 1
assert_count "$TEST_HOME/dotfiles/bashrc" "# Gemini API configuration" 1

echo
echo "Passed: $PASS  Failed: $FAIL"
[[ $FAIL -eq 0 ]]

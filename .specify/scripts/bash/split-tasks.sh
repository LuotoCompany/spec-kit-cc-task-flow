#!/usr/bin/env bash
# Split tasks.md into individual task files for granular implementation

set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/common.sh"

# Parse arguments
JSON_OUTPUT=false
if [[ "${1:-}" == "--json" ]]; then
    JSON_OUTPUT=true
fi

# Get paths
REPO_ROOT=$(get_repo_root)
CURRENT_BRANCH=$(get_current_branch)

# Check if on feature branch
if ! check_feature_branch "$CURRENT_BRANCH"; then
    if $JSON_OUTPUT; then
        echo '{"error": "Not on a feature branch"}'
    fi
    exit 1
fi

# Get feature directory
FEATURE_DIR=$(get_feature_dir "$REPO_ROOT" "$CURRENT_BRANCH")
TASKS_FILE="$FEATURE_DIR/tasks.md"
TASKS_DIR="$FEATURE_DIR/tasks"

# Check if tasks.md exists
if [[ ! -f "$TASKS_FILE" ]]; then
    if $JSON_OUTPUT; then
        echo '{"error": "No tasks.md file found"}'
    else
        echo "ERROR: No tasks.md file found at $TASKS_FILE" >&2
    fi
    exit 1
fi

# Create tasks directory
mkdir -p "$TASKS_DIR"

# Output paths for the command
if $JSON_OUTPUT; then
    cat <<EOF
{
  "FEATURE_DIR": "$FEATURE_DIR",
  "TASKS_FILE": "$TASKS_FILE", 
  "TASKS_DIR": "$TASKS_DIR",
  "message": "Ready to split tasks"
}
EOF
else
    echo "Feature directory: $FEATURE_DIR"
    echo "Tasks file: $TASKS_FILE"
    echo "Tasks directory: $TASKS_DIR"
    echo "Ready to split tasks from tasks.md"
fi

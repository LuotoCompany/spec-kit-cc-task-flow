#!/usr/bin/env bash
# Find the next task to implement or a specific task file

set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/common.sh"

# Parse arguments
JSON_OUTPUT=false
TASK_FILE=""
shift_count=0

while [[ $# -gt 0 ]]; do
    case $1 in
        --json)
            JSON_OUTPUT=true
            shift_count=$((shift_count + 1))
            shift
            ;;
        *)
            TASK_FILE="$1"
            shift
            ;;
    esac
done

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
TASKS_DIR="$FEATURE_DIR/tasks"

# Check if tasks directory exists
if [[ ! -d "$TASKS_DIR" ]]; then
    if $JSON_OUTPUT; then
        echo '{"error": "No tasks directory found. Run split-tasks first."}'
    else
        echo "ERROR: No tasks directory found at $TASKS_DIR" >&2
        echo "Run split-tasks command first to create individual task files." >&2
    fi
    exit 1
fi

# If specific task file provided, use it
if [[ -n "$TASK_FILE" ]]; then
    # Convert relative to absolute if needed
    if [[ ! "$TASK_FILE" = /* ]]; then
        TASK_FILE="$TASKS_DIR/$TASK_FILE"
    fi
    
    if [[ ! -f "$TASK_FILE" ]]; then
        if $JSON_OUTPUT; then
            echo "{\"error\": \"Task file not found: $TASK_FILE\"}"
        else
            echo "ERROR: Task file not found: $TASK_FILE" >&2
        fi
        exit 1
    fi
    
    # Extract task ID from filename
    TASK_ID=$(basename "$TASK_FILE" .md)
else
    # Find first task with status: not_started
    TASK_FILE=""
    for task in "$TASKS_DIR"/T*.md; do
        if [[ -f "$task" ]] && grep -q "^status: not_started" "$task"; then
            TASK_FILE="$task"
            TASK_ID=$(basename "$task" .md)
            break
        fi
    done
    
    if [[ -z "$TASK_FILE" ]]; then
        # Check if there are any in_progress tasks
        in_progress_count=0
        for task in "$TASKS_DIR"/T*.md; do
            if [[ -f "$task" ]] && grep -q "^status: in_progress" "$task"; then
                in_progress_count=$((in_progress_count + 1))
            fi
        done
        
        if $JSON_OUTPUT; then
            if [[ $in_progress_count -gt 0 ]]; then
                echo "{\"error\": \"No tasks with status 'not_started' found. $in_progress_count tasks are in progress.\"}"
            else
                echo '{"error": "All tasks are completed or no tasks found."}'
            fi
        else
            if [[ $in_progress_count -gt 0 ]]; then
                echo "No tasks with status 'not_started' found. $in_progress_count tasks are in progress." >&2
            else
                echo "All tasks are completed or no tasks found." >&2
            fi
        fi
        exit 1
    fi
fi

# Count total tasks and find task number
TOTAL_TASKS=$(ls "$TASKS_DIR"/T*.md 2>/dev/null | wc -l | tr -d ' ')
TASK_NUMBER=$(echo "$TASK_ID" | sed 's/T0*//')

# Output result
if $JSON_OUTPUT; then
    cat <<EOF
{
  "TASK_FILE": "$TASK_FILE",
  "TASK_ID": "$TASK_ID",
  "TASK_NUMBER": "$TASK_NUMBER",
  "TOTAL_TASKS": "$TOTAL_TASKS",
  "FEATURE_DIR": "$FEATURE_DIR"
}
EOF
else
    echo "Next task: $TASK_FILE"
    echo "Task ID: $TASK_ID (Task $TASK_NUMBER of $TOTAL_TASKS)"
    echo "Feature directory: $FEATURE_DIR"
fi

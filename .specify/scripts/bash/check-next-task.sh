#!/usr/bin/env bash
# Check if there are more tasks to implement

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
TASKS_DIR="$FEATURE_DIR/tasks"

# Check if tasks directory exists
if [[ ! -d "$TASKS_DIR" ]]; then
    if $JSON_OUTPUT; then
        echo '{"error": "No tasks directory found"}'
    else
        echo "ERROR: No tasks directory found at $TASKS_DIR" >&2
    fi
    exit 1
fi

# Count tasks by status
not_started_count=0
in_progress_count=0
completed_count=0
total_count=0

for task in "$TASKS_DIR"/T*.md; do
    if [[ -f "$task" ]]; then
        total_count=$((total_count + 1))
        if grep -q "^status: not_started" "$task"; then
            not_started_count=$((not_started_count + 1))
        elif grep -q "^status: in_progress" "$task"; then
            in_progress_count=$((in_progress_count + 1))
        elif grep -q "^status: completed" "$task"; then
            completed_count=$((completed_count + 1))
        fi
    fi
done

# Determine if there are more tasks
has_more_tasks=false
next_action="none"

if [[ $not_started_count -gt 0 ]]; then
    has_more_tasks=true
    next_action="implement"
elif [[ $in_progress_count -gt 0 ]]; then
    has_more_tasks=true
    next_action="resume"
else
    has_more_tasks=false
    next_action="complete"
fi

# Output result
if $JSON_OUTPUT; then
    cat <<EOF
{
  "has_more_tasks": $has_more_tasks,
  "next_action": "$next_action",
  "not_started_count": $not_started_count,
  "in_progress_count": $in_progress_count,
  "completed_count": $completed_count,
  "total_count": $total_count,
  "feature_dir": "$FEATURE_DIR"
}
EOF
else
    echo "Task Status Summary:"
    echo "  Not started: $not_started_count"
    echo "  In progress: $in_progress_count"
    echo "  Completed: $completed_count"
    echo "  Total: $total_count"
    echo ""
    
    if [[ $not_started_count -gt 0 ]]; then
        echo "There are $not_started_count tasks ready to implement."
        echo "Run the implement command to start the next task."
    elif [[ $in_progress_count -gt 0 ]]; then
        echo "There are $in_progress_count tasks in progress."
        echo "Resume work on in-progress tasks or mark them as completed."
    else
        echo "All tasks are completed! 🎉"
        echo "Feature implementation is done."
    fi
fi

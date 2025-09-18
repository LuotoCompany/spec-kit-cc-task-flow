#!/usr/bin/env bash
# Script to automatically implement all tasks in current feature branch
# Continues until no more tasks are found, then prints 'feature implemented'

set -euo pipefail

# Get the directory of this script
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[0;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

# Function to parse and print JSON output
parse_and_print_json() {
    local json_line="$1"
    
    # Parse different types of JSON messages
    if echo "$json_line" | jq -e '.type == "system" and .subtype == "init"' > /dev/null 2>&1; then
        echo -e "${CYAN}[SYSTEM]${NC} Claude Code initialized"
        echo -e "  Model: $(echo "$json_line" | jq -r '.model')"
        echo -e "  Session ID: $(echo "$json_line" | jq -r '.session_id')"
        echo ""
    elif echo "$json_line" | jq -e '.type == "assistant"' > /dev/null 2>&1; then
        local content=$(echo "$json_line" | jq -r '.message.content[]?.text // empty')
        if [ -n "$content" ]; then
            echo -e "${GREEN}[ASSISTANT]${NC} $content"
        fi
    elif echo "$json_line" | jq -e '.type == "user"' > /dev/null 2>&1; then
        # Extract tool results for task info
        local tool_result=$(echo "$json_line" | jq -r '.message.content[]?.content // empty' | head -n 1)
        if echo "$tool_result" | jq -e '.TASK_ID' > /dev/null 2>&1; then
            local task_id=$(echo "$tool_result" | jq -r '.TASK_ID')
            local task_number=$(echo "$tool_result" | jq -r '.TASK_NUMBER')
            local total_tasks=$(echo "$tool_result" | jq -r '.TOTAL_TASKS')
            echo -e "${BLUE}[TASK INFO]${NC} Found task $task_id ($task_number/$total_tasks)"
        fi
    elif echo "$json_line" | jq -e '.type == "result"' > /dev/null 2>&1; then
        local result=$(echo "$json_line" | jq -r '.result')
        local is_error=$(echo "$json_line" | jq -r '.is_error')
        if [ "$is_error" = "true" ]; then
            echo -e "${RED}[ERROR]${NC} $result"
        else
            echo -e "${GREEN}[SUCCESS]${NC} $result"
        fi
        echo -e "  Total cost: \$$(echo "$json_line" | jq -r '.total_cost_usd')"
        echo ""
    fi
}

# Main loop
echo -e "${CYAN}Starting feature implementation...${NC}\n"

while true; do
    # Check if there's a next task
    echo -e "${YELLOW}Checking for next task...${NC}"
    
    # Run find-next-task.sh to check if there are more tasks
    if ! .specify/scripts/bash/find-next-task.sh --json > /dev/null 2>&1; then
        echo -e "${GREEN}✅ Feature implemented!${NC}"
        echo -e "${GREEN}All tasks have been completed.${NC}"
        break
    fi
    
    # Get task info
    TASK_INFO=$(.specify/scripts/bash/find-next-task.sh --json)
    TASK_ID=$(echo "$TASK_INFO" | jq -r '.TASK_ID')
    TASK_NUMBER=$(echo "$TASK_INFO" | jq -r '.TASK_NUMBER')
    TOTAL_TASKS=$(echo "$TASK_INFO" | jq -r '.TOTAL_TASKS')
    
    echo -e "${BLUE}Implementing task $TASK_ID ($TASK_NUMBER/$TOTAL_TASKS)...${NC}\n"
    
    # Run claude with the implement command and parse output
    claude -p "/implement" --model sonnet --dangerously-skip-permissions --output-format stream-json --verbose 2>&1 | while IFS= read -r line; do
        # Check if line is valid JSON
        if echo "$line" | jq empty 2>/dev/null; then
            parse_and_print_json "$line"
        else
            # Non-JSON output (like command prompt)
            if [ -n "$line" ]; then
                echo "$line"
            fi
        fi
    done
    
    # Check exit status of claude command
    if [ ${PIPESTATUS[0]} -ne 0 ]; then
        echo -e "${RED}[ERROR]${NC} Claude command failed. Stopping implementation."
        exit 1
    fi
    
    echo -e "${YELLOW}Task $TASK_ID completed. Moving to next task...${NC}\n"
    echo -e "${CYAN}─────────────────────────────────────────────────────────────${NC}\n"
done

echo -e "\n${GREEN}🎉 Feature implementation complete!${NC}"

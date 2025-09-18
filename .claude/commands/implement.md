---
description: Implement a single task from the split task files, with full context of the plan.
---

Given a task file path as an argument (or find the next not_started task), do this:

**Context Management Note**: If this command is run after completing a previous task, start with a minimal context containing only:
- Brief summary of completed tasks (one line each, just "T001: Created X" format)
- List of files modified so far (paths only)
- The current task details
- Relevant design documents for this specific task

1. Run `.specify/scripts/bash/find-next-task.sh --json "$ARGUMENTS"` from the repo root and parse JSON for TASK_FILE, TASK_ID, TASK_NUMBER, TOTAL_TASKS, FEATURE_DIR. All paths must be absolute.

2. If no task with status 'not_started' is found:
   - Report that all tasks are either in_progress or completed
   - Show summary of task completion status
   - Exit gracefully

3. If a task is found, prepare minimal context:
   - Read the specific task file content
   - Read plan.md from FEATURE_DIR (always needed for overall architecture)
   - **Selectively** read only design documents relevant to this task:
     * If task mentions "API" or "endpoint" → read contracts/
     * If task mentions "database" or "migration" → read data-model.md
     * If task mentions "test" scenarios → read quickstart.md
   - Do NOT read:
     * Previous task implementation details
     * Full conversation history
     * Unrelated design documents
   - If continuing from previous tasks, include only:
     * Brief one-line summaries of completed tasks
     * List of files created/modified (paths only)

4. Update task status to 'in_progress':
   - Modify the status line in the task file
   - Add a timestamp for when work started

5. Report starting work:
   - Display: "Starting to work on task {TASK_ID} ({TASK_NUMBER}/{TOTAL_TASKS})"
   - Show the task description
   - List any dependencies or parallel execution notes

6. Implement the task:
   - Follow the task instructions precisely
   - Use the full plan context for consistency
   - Create/modify files as specified in the task
   - Run tests if the task involves testing
   - Ensure code follows project conventions

7. Upon completion:
   - Update task status to 'completed'
   - Add completion timestamp
   - Add implementation notes if relevant
   - Report what was accomplished

8. Check for continuation:
   - Run `.specify/scripts/bash/check-next-task.sh --json` to see if there are more tasks
   - If tasks remain, suggest running the implement command again
   - If all tasks done, report feature completion

Note: Implementation should be thorough but focused on the specific task. The full plan provides context but each task should be atomic and completable independently (respecting dependencies).

**Important**: When this command is triggered by the after-task-completion hook, it should start with a fresh Claude Code context. The hook ensures that only essential information is carried forward, preventing context overflow and maintaining focus on the current task.

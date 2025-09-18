---
description: Split the tasks.md file into individual task files for granular implementation control.
---

Given a feature branch or spec directory, do this:

1. Run `.specify/scripts/bash/split-tasks.sh --json` from the repo root and parse JSON for FEATURE_DIR, TASKS_FILE, and TASKS_DIR. All future file paths must be absolute.

2. Read and parse the tasks.md file to extract individual tasks:
   - Look for task patterns like `- [ ] T001` or `T001 [P]` followed by the description
   - Extract the full task line including checkbox, ID, [P] marker if present, and description
   - Group tasks by their phase/section headers (e.g., "Phase 3.1: Setup")
   - Note any explicit dependencies mentioned in the Dependencies section

3. Create individual task files:
   - Create TASKS_DIR directory if it doesn't exist (already created by script)
   - For each task (T001, T002, etc.), create a file named `T001.md`, `T002.md`, etc.
   - File structure:
     ```markdown
     status: not_started
     id: T001
     description: <task description>
     phase: <phase name from section header>
     parallel: true/false (based on [P] marker)
     dependencies: [list of task IDs if any]
     
     ## Task Details
     <full task description with file paths>
     
     ## Context
     See plan.md for overall implementation context.
     ```

4. Generate an index file at TASKS_DIR/index.md:
   ```markdown
   # Task Index for <feature-name>
   
   ## Progress Summary
   - Total tasks: X
   - Not started: X
   - In progress: 0
   - Completed: 0
   
   ## Tasks by Phase
   
   ### Phase X.X: <Name>
   - [ ] T001: <description> (not_started)
   - [ ] T002: <description> (not_started)
   ...
   ```

5. Verify the split was successful:
   - Count task files created vs tasks in original tasks.md
   - Ensure each file has proper status header
   - Check that parallel markers and dependencies are preserved

6. Report results with:
   - Number of task files created
   - Path to tasks directory: TASKS_DIR
   - Summary: "Split X tasks into individual files"
   - Next step: "Run 'implement' command to start implementation"

Use absolute paths with the repository root for all file operations to avoid path issues.

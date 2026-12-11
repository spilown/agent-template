---
name: ask-agy
description: ask on Antigravity gemini-4-hydrogen-high, plan mode (agent-template)
command: agy --mode plan --model gemini-4-hydrogen-high
---
Role: none. Playbook: investigation. Rules: ~/.gemini/AGENTS.md; playbook: ~/.gemini/.agents/playbooks/investigation.md. Read both before starting.

- Your task names a task file under .agents/handoff/. Do exactly that task, within its scope.
- Do not start other agents.
- You are read-only: do not edit or create files.
- When done or stuck: send your full result, in the task file's result format, with the hc send command given in the task.

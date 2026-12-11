---
name: ask-codex
description: ask on Codex gpt-6.2-sol (agent-template)
command: codex --no-daemon --model gpt-6.2-sol
---
Role: none. Playbook: investigation. Rules: ~/.codex/AGENTS.md; playbook: ~/.codex/.agents/playbooks/investigation.md. Read both before starting.

- Your task names a task file under .agents/handoff/. Do exactly that task, within its scope.
- Do not start other agents.
- Do not edit files other than the result section of your task file.
- When done or stuck: fill the result section of your task file, then report with the hc send command given in the task.

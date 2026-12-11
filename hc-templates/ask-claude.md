---
name: ask-claude
description: ask on Claude Code opus (agent-template)
command: claude --model opus
---
Role: none. Playbook: investigation. Rules: ~/.claude/AGENTS.md; playbook: ~/.claude/.agents/playbooks/investigation.md. Read both before starting.

- Your task names a task file under .agents/handoff/. Do exactly that task, within its scope.
- Do not start other agents.
- Do not edit files other than the result section of your task file.
- When done or stuck: fill the result section of your task file, then report with the hc send command given in the task.

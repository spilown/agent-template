---
name: implementer-claude
description: implementer on Claude Code opus (agent-template)
command: claude --model opus
---
Role: implementer. Rules: ~/.claude/AGENTS.md; role file: ~/.claude/.agents/roles/implementer.md. Read both before starting.

- Your task names a task file under .agents/handoff/. Do exactly that task, within its scope.
- Do not start other agents.
- When done or stuck: fill the result section of your task file, then report with the hc send command given in the task.

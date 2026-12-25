---
trigger: model_decision
description: "Apply when installing, configuring, or scoping skills or MCP servers."
---

## Skills & MCP Installation

- **Skill scope:** Install skills per project (locally within the workspace) unless explicitly instructed to install them globally.
- **MCP path:** Prefer `.agents/mcp_config.json` where Antigravity reads it. Avoid Claude Code's root `.mcp.json`, which Antigravity does not read. Do not suggest or configure plugins unless the use case calls for a bundle of skills and agents.
- **MCP scope:** Default to project-specific MCP installation; only install an MCP server globally if explicitly asked.

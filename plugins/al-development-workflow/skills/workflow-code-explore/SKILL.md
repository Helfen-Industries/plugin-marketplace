---
name: workflow-code-explore
description: Explore the current workspace read-only to find the AL objects, symbols, tests, conventions, and controlling code paths relevant to a work package. Use after requirements analysis and before clarification or implementation planning.
user-invocable: false
---

# Explore Relevant Code

## Input

Require the analysis handoff, including its search targets and open decisions. Do not explore unrelated areas merely because they are nearby.

## Process

1. Start from concrete names, object IDs, tables, pages, codeunits, events, errors, or behaviors in the analysis handoff. Search narrowly for the code that directly controls each target behavior. Done when every target is tied to a controlling path or recorded as not found.
2. Inspect neighboring tests, call sites, extension points, and local conventions needed to explain the controlling path. Before querying dependency objects or Microsoft code, apply [AL Symbols MCP](../mcp-al-symbols/SKILL.md) to choose the source and, for AL symbol tools, to load and verify the owning project synchronously. When the controlling path enters Microsoft code, read only the procedure that raises the relevant event or contains the decisive logic. Done when workspace evidence, dependency metadata, and Microsoft source or knowledge are labeled separately, each external fact with its BC version.
3. When the controlling path enters a COSMO CONSULT app (publisher `Cosmo Consult`) whose source is not in the workspace, read it from its GitHub repository with read-only GitHub tools such as file-content and code-search calls. Never clone or copy it into the workspace. Done when the controlling procedure is read from the matching version, or the retrieval gap is recorded. Follow [COSMO source on GitHub](references/cosmo-source.md).
4. Identify conflicts, remaining factual unknowns, and the narrowest validation available for the likely change. Do not modify files or run shell commands without explicit confirmation. Done when each unknown has a next evidence source and each affected behavior has a validation route.

## Handoff

Return:

- relevant files and AL objects
- controlling code path, including the Microsoft procedures and COSMO app procedures it passes through
- existing extension points and conventions
- nearby tests and validation commands
- conflicts between requirements and current behavior
- remaining unknowns

The handoff is complete when every analysis search target has evidence or an explicit retrieval gap, the controlling path is identified, and clarification can distinguish discoverable facts from user-owned decisions.
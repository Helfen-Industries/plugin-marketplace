# Helfen Agent Marketplace

Private agent plugin marketplace for GitHub Copilot (VS Code and Copilot CLI) and Claude Code. Both hosts read the same `skills/` folders; each has its own manifests:

| Host | Marketplace | Plugin manifest |
|---|---|---|
| GitHub Copilot | `.github/plugin/marketplace.json` | `plugins/<plugin>/plugin.json` (Agent Plugins 1.0) |
| Claude Code | `.claude-plugin/marketplace.json` | `plugins/<plugin>/.claude-plugin/plugin.json` |

Keep names, versions, and descriptions identical in all four places; the validator enforces names and versions.

## Install

Authenticate Git for the private repository, then register the marketplace and install the plugins.

### GitHub Copilot CLI

```powershell
copilot plugin marketplace add Helfen-Industries/plugin-marketplace
copilot plugin install al-development-workflow@helfen-agent-marketplace
copilot plugin install agent-development@helfen-agent-marketplace
copilot plugin install obsidian-vault@helfen-agent-marketplace
```

List the installed plugin:

```powershell
copilot plugin list
```

### Claude Code

Run inside a Claude Code session:

```text
/plugin marketplace add Helfen-Industries/plugin-marketplace
/plugin install al-development-workflow@helfen-agent-marketplace
/plugin install agent-development@helfen-agent-marketplace
/plugin install obsidian-vault@helfen-agent-marketplace
```

Claude Code clones the private repository with your Git credentials. Background auto-updates need `GITHUB_TOKEN` (or `GH_TOKEN`) in the environment. Skills are invoked the same way in both hosts, for example `/al-development-workflow:workflow-work-package-begin`.

For local development, register the working copy instead: `/plugin marketplace add "C:\Dev\AI Projects\plugin-marketplace"`.

## AL Development

See the [AL Development Workflow guide](plugins/al-development-workflow/README.md) for prerequisites, contents, generated artifacts, safety gates, and the complete delivery sequence.

Start a work package with either a source reference or a directly supplied requirement:

```text
/al-development-workflow:workflow-work-package-begin <reference or requirement with acceptance criteria>
/al-development-workflow:workflow-spec-estimate <path to canonical spec>
/al-development-workflow:workflow-spec-implement <path to canonical spec>
/al-development-workflow:al-test-document-scenarios <assigned Task or spec path, feature, and feature code>
/al-development-workflow:al-test-run-tdd <scenario ID, test method, feature suite, or test app>
/al-development-workflow:al-doc-screenshots <plan folder, scenario document, or Task>
/al-development-workflow:workflow-code-review <canonical spec path and implemented change>
/al-development-workflow:workflow-pull-request-create <canonical spec path and reviewed implementation>
/al-development-workflow:workflow-actuals-record <plan folder> [active hours]
/al-development-workflow:simplify-code <implemented AL change or files to simplify>
/al-development-workflow:simplify-codebase <repository, app, or subsystem scope>
/al-development-workflow:workflow-decisions-grill <subject and unresolved decisions>
```

Azure DevOps retrieval requires the separately installed and enabled `cosmo-bc-dev@agent-plugin-marketplace` plugin, which contributes the `ado-remote-mcp` server. The workflow resolves its Work Item Tracking tools on demand, so the remote server does not need to be connected before the workflow starts.

For an assigned Azure DevOps Task, the workflow keeps that Task as the entry and traceability reference, then retrieves its direct parent User Story as the authoritative source for title, description, acceptance criteria, specification identity, and test-scenario IDs. A missing or inaccessible parent blocks specification rather than promoting the Task description into a requirement. GitHub issues and direct input act as both entry and requirement source. All branches analyze requirements, explore relevant AL code, clarify unresolved decisions, and produce the same canonical technical spec after confirmation.

`workflow-spec-estimate` estimates the developer's active human effort for AI-assisted delivery from start values calibrated by recorded actuals, and `workflow-spec-implement` implements the ready spec. `al-test-document-scenarios` maintains stable Given/When/Then specifications, while `al-test-run-tdd` proves the implemented behavior. Both test skills are user-invocable and may also be invoked by agents when a workflow detects missing scenario documentation, test drift, or required executable validation. `al-doc-screenshots` documents an implemented work package with screenshots on its Azure DevOps Task from reproducible demo data built on the test library codeunits, and asks before building missing demo-data infrastructure. `workflow-code-review` runs `simplify-code`, performs a findings-first whole-change review, repairs unambiguous defects, and produces the `Ready for pull request` gate. `workflow-pull-request-create` synchronizes implemented-test documentation, creates Story-based non-technical customer documentation under `docs/features`, reviews that documentation-only diff, prepares the PR description, routes the confirmed PR to GitHub or Azure Repos from explicit repository context, and then asks one skippable active-time question that `workflow-actuals-record` stores for estimate calibration. `simplify-codebase` remains a read-only repository-wide audit. Supporting workflow and MCP primitives remain hidden from the slash-command menu.

AL code exploration uses the hidden `mcp-al-symbols` primitive to select the owning AL project, load package symbols before querying, and recover safely from an empty package index.

On first source-reference or pull-request use in a repository, it creates `.github/copilot/work-package-context.json` after confirmation. Direct requirements do not require this setup. The file stores non-secret work-item defaults and an independent pull-request provider: `azure-devops` for the legacy Azure Repos setup or `github` for the current GitHub repository setup. The same confirmed setup adds a root `.gitignore` rule so the repository-local context is not committed.

## Agent Development

See the [Agent Development guide](plugins/agent-development/README.md) for contents, examples, and the skill-authoring workflow.

The Agent Development plugin provides reusable disciplines and workflows for authoring agent-facing files:

```text
/agent-development:create-agent-skill
```

It includes skill creation and writing-for-agents guidance and is the home for future agent, prompt, instruction, and workflow-development skills.

## Obsidian Vault

See the [Obsidian Vault guide](plugins/obsidian-vault/README.md) for the working concept, contents, and examples.

The plugin maintains a personal Obsidian knowledge vault with one folder per customer and per internal project: fact sheets, ADRs, concepts in technical-spec Part A structure, processes, meeting notes, and tasks for the vault's task board. Its read-only `vault-customer-context` brief is used by `workflow-work-package-begin` when installed:

```text
/obsidian-vault:vault-customer-context <customer, project, or repository> [work item ID]
/obsidian-vault:vault-task-create <mail text, work item ID, or inbox mail> [customer or project]
/obsidian-vault:vault-meeting-note <customer or project> <date> <title> and notes
/obsidian-vault:vault-concept-create <customer or project> <work item or topic>
```

## Validate

Run the repository checks before publishing:

```powershell
powershell -NoProfile -File ./scripts/validate-marketplace.ps1
```

The checks validate the Copilot and Claude Code manifests and their consistency, versions, source paths, skill metadata, host-specific wording in skills, internal links, eval coverage, and common secret patterns. With Claude Code installed, also run `claude plugin validate .`; CI runs both.

## Release

1. Update the changed plugin's version in its `plugin.json`, its `.claude-plugin/plugin.json`, and its entries in `.github/plugin/marketplace.json` and `.claude-plugin/marketplace.json`.
2. Update the changed plugin's `CHANGELOG.md`.
3. Run the validator and complete a local installation smoke test in Copilot CLI and Claude Code.
4. Create a matching Git tag and GitHub Release.

## Security

Review every plugin before installation because plugins can contain instructions, scripts, hooks, and MCP servers. Never commit credentials. See [SECURITY.md](SECURITY.md) for reporting and release requirements.
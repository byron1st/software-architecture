# software-architecture

Agent skills for documenting, reconstructing, and verifying software architecture with C&C (Component-and-Connector) and context views. They ship as one plugin for Claude Code, Codex, Grok Build, and Cursor (including the legacy `cursor-agent` CLI).

## Skills

| Skill | What it does | Starts |
| --- | --- | --- |
| `cnc-view-authoring` | Writes, edits, and reviews C&C diagrams in the C&C Diagram DSL (`cnc` code blocks, `.cnc` files) | On its own, or by name |
| `cnc-view-reconstruction` | Reconstructs one C&C view from the source of one or more repositories, and stops twice for your review: connectors, then components | On its own, or by name |
| `create-design-verification-skill` | Generates `verify-design-<system>` in your repository: the architecture drivers and decisions you confirmed, a C4 context view, and a runtime C&C view, plus a check of a proposed design against them | By name only |
| `maintain-design-verification-skill` | Compares that generated skill with the code and asks you about each difference | By name only |

The skills read each other, so install them together.

## Documentation

- [C&C views](docs/cnc-view.md): what a C&C view is, its concepts, and what belongs in one
- [C&C Diagram DSL](plugins/software-architecture/skills/cnc-view-authoring/references/dsl.md): the grammar reference

To edit `.cnc` files with a live preview, use [DiagramPad for Orca](https://github.com/byron1st/diagrampad-orca-plugin).

## Install

### Claude Code

```
/plugin marketplace add byron1st/software-architecture
/plugin install software-architecture@software-architecture
```

### Codex

```bash
codex plugin marketplace add byron1st/software-architecture
codex plugin add software-architecture@software-architecture
```

### Grok Build

```bash
grok plugin marketplace add byron1st/software-architecture
grok plugin install software-architecture --trust
```

### Cursor and the legacy `cursor-agent` CLI

Copy the plugin into Cursor's local plugin folder, then restart Cursor or `cursor-agent`:

```bash
git clone https://github.com/byron1st/software-architecture
mkdir -p ~/.cursor/plugins/local
cp -R software-architecture/plugins/software-architecture ~/.cursor/plugins/local/
```

To update, pull, delete the old copy, and copy again.

## Repository layout

```
plugins/software-architecture/     # the plugin: everything a user installs
  skills/                          # one copy of each skill, shared by every host
  plugin.json                      # manifest for Codex and Grok Build
  .claude-plugin/plugin.json       # manifest for Claude Code
  .cursor-plugin/plugin.json       # manifest for Cursor
.claude-plugin/marketplace.json    # marketplace catalogs, one per host
.agents/plugins/marketplace.json   #   Codex
.grok-plugin/marketplace.json
.cursor-plugin/marketplace.json
docs/                              # documentation, not installed with the plugin
```

When you change the plugin:

- Raise `version` in all three manifests together. Installed copies are only offered an update when it changes.
- Refer to another skill by a relative path (`../<skill>/SKILL.md`). Where a plugin is installed differs per host, so an absolute path breaks.
- A skill that starts by name only needs both switches: `disable-model-invocation: true` in `SKILL.md`, and `allow_implicit_invocation: false` in `agents/openai.yaml` for Codex.

## License

[MIT](LICENSE)

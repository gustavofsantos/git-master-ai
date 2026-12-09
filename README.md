# GitMaster skills for coding agents

Skills that teach a coding agent to use the [GitMaster](https://github.com/gustavofsantos/git-master) command line. They need `gitmaster` on `PATH`.

| Skill | What it teaches the agent |
|---|---|
| `gitmaster` | Work through your review comments (`gitmaster review`): list the open ones, change the code, mark each one handled with a summary, ask with a reply when a comment is unclear, never resolve one. |
| `create-reviewer` | Write a reviewer with you: a small agent reviewer limited to one point of view, such as duplicate processing or money that stops adding up, saved with `gitmaster review reviewer add`. |
| `run-reviewers` | Run every reviewer on the branch's change, one read-only agent each, that writes its findings as review comments with a severity and records a verdict (`pass`, `attention` or `risk`). |

The skills live in `gitmaster/skills/`. The same folder is a plugin for Claude Code and for Cursor.

## Install

### Claude Code

```sh
claude plugin marketplace add gustavofsantos/git-master-ai
claude plugin install gitmaster@gitmaster
```

To update: `claude plugin marketplace update gitmaster`, then `claude plugin update gitmaster@gitmaster`.

### Cursor

Add this repository as a plugin marketplace (in the Cursor dashboard, Settings → Plugins → Import from Repo, or `cursor-agent plugin marketplace add https://github.com/gustavofsantos/git-master-ai`) and install the `gitmaster` plugin from it.

### Any agent that reads skills

Copy the skill folders where your agent looks for skills, for example:

```sh
git clone https://github.com/gustavofsantos/git-master-ai
cp -R git-master-ai/gitmaster/skills/* ~/.claude/skills/    # Claude Code, also read by Cursor
cp -R git-master-ai/gitmaster/skills/* ~/.agents/skills/    # Cursor, Codex and others
```

## Use

- "Address the review comments" uses `gitmaster`.
- "Create a reviewer for duplicate processing" uses `create-reviewer`.
- "Run the reviewers on this branch" uses `run-reviewers`.

## Versioning

The plugin has one semantic version, written in both manifests (`gitmaster/.claude-plugin/plugin.json` and `gitmaster/.cursor-plugin/plugin.json`). Raise it in both when a skill changes. `scripts/check.sh` checks the JSON, the versions, the marketplaces and each skill's front matter; CI runs it on every push.

- **1.1.0**: `create-reviewer` builds a reviewer on what correct means for this point of view: the invariants and the guard that keeps each one, past incidents from the history, and what is safe. It tests the reviewer before saving it, on the reverse of a past fix (it must flag it) and on a safe change (it must pass it). `run-reviewers` holds every finding to an evidence bar: in the change, breaks a named invariant past its guard, with a concrete sequence of events.
- **1.0.0**: the plugin is now just the three skills above, for Claude Code and Cursor. The MCP server, the hooks, the sub-agents and the skills `propose-memories`, `consolidate`, `prepare`, `inbox` and `write-reviewer` are removed.

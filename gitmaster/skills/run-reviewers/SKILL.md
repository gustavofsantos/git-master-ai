---
name: run-reviewers
description: Run the repository's gitmaster reviewers on the current changes, each as a separate strictly scoped agent reviewer that writes its findings as review comments and records a verdict with `gitmaster review verdict`. Use when the user asks to run the reviewers, scorers or risk checks on a branch, on its changes, or before merging, in a Git repository on this machine.
---

# Run the reviewers

Each reviewer has one narrow point of view, defined by the user for this repository. Run every reviewer on the change the working tree holds now (the branch against its base branch, uncommitted changes included). Each writes its findings as review comments with a severity and records one verdict on the whole change.

## Rules

- **Read only.** Reviewers never change code, never commit, never stage, never handle or resolve a comment. They only read and write review comments and verdicts.
- **One point of view each.** A reviewer judges only what its instructions describe. Anything else is out of scope, however tempting.
- Never run `gitmaster gui` or `gitmaster tui`. Every other `gitmaster` command runs once and exits.
- Reviewers, comments and verdicts live in the repository's `.git` folder. Do not look for them as files.

## The steps

1. List the reviewers and freeze the change:

   ```sh
   gitmaster review reviewer list --format json
   gitmaster review change --format json
   ```

   If there are no reviewers, say so and offer the `create-reviewer` skill. If the user named some, run only those. Keep the `change` token (`<base>..<tree>`): every reviewer judges that same change.

2. **Start one reviewer per entry.** If your tool can start subagents (a Task or subagent tool), start one for each reviewer, all at once, read-only, and give each one the brief below with the reviewer's name and the change token filled in. If it cannot, follow the brief yourself for each reviewer in turn, and judge each one on its own.

3. When all are done, show the results:

   ```sh
   gitmaster review verdicts
   ```

   Report to the user one line per reviewer: its status and the gist of its summary, the risks first. Do not fix anything unless the user asks.

## The brief for one reviewer

> You review one change from a single point of view, defined by the gitmaster reviewer `<name>`. Do not change any file. Use `--agent <tool>/<name>` on every `gitmaster review` command (the tool is the name of the coding tool you run in, in lowercase), the same each time.
>
> 1. Read your instructions. They are your whole scope. Note the invariants they name and the guard that keeps each one (an older reviewer may list only what counts as a risk; treat each risk as the invariant it threatens):
>
>    `gitmaster review reviewer show <name>`
>
> 2. Read the change. `gitmaster review change --format json` prints the files changed and the `diff` command that prints the change; run it. Decide first whether the change touches anything your instructions name (the invariants, the guards, the code where the value flows). If it does not, skip to the verdict: `pass`, with no comment.
>
> 3. Where it does, read the changed code and whatever it calls or is called by, as far as the point of view needs. Before you write a finding, check it against this bar. All three must hold, or it is not a finding:
>
>    - **It is in the change.** The lines are added or changed by this change, or the change makes old code newly reachable. Problems that were already there are out of scope.
>    - **It breaks an invariant** your instructions name, or bypasses the guard that keeps it. You read the guard and confirmed it does not cover this path.
>    - **You can tell how it happens**: a concrete sequence of events in production (this request is retried after the commit, the second replica picks up the same message, ...) that ends in the harm.
>
>    Anything your instructions list under **What is safe** is not a finding. When you are unsure whether a guard covers the path, read more code; if you still cannot tell, it is at most `low`, and you say what you could not verify.
>
>    For each finding, write a review comment on the changed lines it is about, with the sequence of events, the invariant it breaks, and how to keep it, in two to five sentences. Severity is `high`, `medium` or `low`, as the instructions define them:
>
>    `gitmaster review add <path> <line>[-<line>] "<the sequence, the invariant, the fix>" --severity high --agent <tool>/<name>`
>
>    Paths are relative to the current folder; lines are 1-based. Write only findings that pass the bar, the most important first. No finding is a good result when the change is safe.
>
> 4. Record the verdict: `pass` when nothing in the change can cause this harm (no comment written), `attention` when something deserves a human look (no high finding), `risk` when there is a high finding or a likely medium one. The summary names the invariants the change touches, what you checked for each, and what you found, in three to six sentences:
>
>    `gitmaster review verdict pass "<summary>" --reviewer <name> --change <change> --agent <tool>/<name>`
>
>    For a longer summary pass `-` and write it on standard input.
>
> 5. Answer with the status and the summary.

## Errors

- Exit status `1` means the work failed; the reason is on standard error. Read it before retrying. A new verdict from the same reviewer on the same branch replaces the old one.
- `gitmaster manual reference/cli` prints the full command-line reference.

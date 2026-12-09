---
name: create-reviewer
description: Create a gitmaster reviewer, a small agent reviewer with one strictly limited point of view (such as duplicate processing or money that stops adding up) that coding agents later run on a branch's changes. Use when the user asks to create, write, change or remove a reviewer, scorer or risk check for `gitmaster review`.
---

# Create a reviewer

A reviewer is a short set of instructions for an agent that reviews a change from **one** point of view and nothing else: "can this change make a job process the same message twice?", "can this change make the ledger and the payment provider disagree?". Agents run reviewers with the `run-reviewers` skill. A reviewer's findings are ordinary review comments with a severity, and it ends with a verdict on the whole change: pass, attention or risk.

Reviewers belong to the repository. They live in its `.git` folder, never in the working tree: write them only with `gitmaster review reviewer`, never as files.

## What makes a reviewer good

A reviewer is only as good as its picture of **correct**. A reviewer that knows only risky patterns ("a retry without a key", "a float for money") flags every match and misses the bug that matches no pattern. A good reviewer knows:

- **The invariants**: the few statements that must always hold for this point of view, in this system's words. "Every charge row has a unique `idempotency_key`, and `charge()` returns the existing row when the key exists." "`balance` always equals the sum of `ledger_entries` for the account."
- **Where each invariant is kept**: the guard, the transaction, the unique index, the lock, the test that pins it, with real file and symbol names. Correct code goes through the guard; a finding is a change that adds a path around it, weakens it, or breaks the assumption it relies on.
- **How it fails in production**: what actually runs concurrently, retries or arrives twice, so the reviewer judges likelihood, not theory.
- **What has gone wrong before**: past incidents and fix commits are the best evidence of real problems in this codebase.

And it must hold its findings to an **evidence bar**: a finding names the changed lines, the invariant they break, and a concrete sequence of events that leads to the harm. If the reviewer cannot write that sequence, or the guard covers the path, it is not a finding. Silence on a safe change is the reviewer working, not failing.

## The steps

1. **Ask what to protect.** One question at a time, short:
   - What must never happen, and what would it cost? (a charge applied twice, a report that disagrees with the ledger, a message lost)
   - Has it happened before? Ask for incidents, bug reports, or fix commits.
   - How does the system run in production? (replicas, workers, retries, queues and their delivery guarantees, schedulers, transactions, caches)
   - Where does the value flow in the code? Ask for the folders, modules or entry points.
   If the user gives only a name, propose answers from the code, mark each one as a guess, and ask the user to confirm or correct them. Never save a reviewer built on unconfirmed guesses about production.

2. **Find what correct looks like in the code.** Read the entry points, the shared helpers, the schema (unique constraints, foreign keys), the guards, and the tests that pin the behavior. Search the history for past fixes of this kind:

   ```sh
   git log --oneline -i --grep='<words like: duplicate, idempotent, double, retry, race>' -- <the folders>
   ```

   Read two or three of those fixes: each one shows a real bug and the guard that now prevents it. Write down the invariants and, for each, the exact place that keeps it. Every path and name you write must exist; check them.

3. **Write the reviewer** with the template below, under about 100 lines. It must be specific to this codebase: invariants, guards and files, not general advice. A sentence that would fit any codebase ("check for race conditions") does not belong. Keep its scope strict: list what is **out of scope**.

4. **Test it before saving.** Run the reviewer in your head, without writing comments or verdicts, on two changes:
   - **A known bug**: the reverse of a past fix, which reintroduces the bug: `git diff <fix> <fix>^`. The reviewer must flag it, at the right severity, with a scenario that matches what happened.
   - **A safe change** that touches the same code: a recent commit in those folders that caused no problem. The reviewer must pass it with no finding.
   If there is no past fix, write a small hypothetical diff that bypasses the main guard, and use it as the bug. If the reviewer misses the bug, make the invariant or the guard more precise. If it flags the safe change, add the pattern to **What is safe**. Tell the user what the test showed.

5. **Save it** under a short name of `a-z`, `0-9` and `-`:

   ```sh
   gitmaster review reviewer add duplicate-processing - <<'REVIEWER'
   ...the text...
   REVIEWER
   ```

   To change one, read it with `gitmaster review reviewer show <name>` and save it with `--replace`. `gitmaster review reviewer list` lists them; `gitmaster review reviewer remove <name>` removes one, only when the user asks.

6. **Tell the user** the name, the one-line description, the invariants it guards, what the test showed, and that they can run every reviewer with a request like "run the reviewers on this branch". Add that when a finding turns out wrong, they can ask you to update the reviewer: the false positive goes into **What is safe**, with the reason.

## Template

```markdown
---
title: Duplicate processing
description: Can this change make a job or message be processed more than once?
---

## Point of view
One or two sentences: the harm this reviewer looks for, and what it costs the business.

## Invariants
The statements that must always hold, each with where it is kept:
1. Every charge is created through `charge()` in `src/billing/charge.rs`, which inserts with the request's `idempotency_key`; the unique index `charges_idempotency_key` makes a second insert fail and `charge()` returns the existing row.
2. ...

## How this system runs
Only the facts that change the likelihood: replicas, workers, queues and their delivery guarantees (at-least-once?), retries and their backoff, schedulers that can overlap, transaction isolation.

## What counts as a finding
A changed line that breaks or bypasses an invariant, with a concrete sequence of events in production. Severity by harm and likelihood here:
- High: the harm happens under normal operation (a retry, a redelivery, two replicas). Example: a new side effect before the key check in `...`.
- Medium: it needs an unusual but real condition (a crash between two writes, a timeout after commit).
- Low: a weakening with no path to harm today (a guard made easier to bypass by the next change).

## What is safe
Patterns that look risky here but are not, and why: "a retry inside `with_idempotency()` is safe: the key covers it".

## Past incidents
One line each: what happened, the fix commit, the invariant it broke.

## Out of scope
Everything else: style, naming, performance, test coverage, other kinds of risk, and code the change does not touch or make newly reachable.

## Verdict
- pass: the change touches no invariant, or keeps every one.
- attention: a medium or low finding, or an invariant the change touches in a way you could not fully verify.
- risk: at least one high finding, or a medium one likely in production.
```

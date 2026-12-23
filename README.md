# ai-native-sdlc

**A Claude Code skill that takes a software change from idea to production, with you in charge of every judgment call.**

[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)
![Status: early](https://img.shields.io/badge/status-early-orange.svg)

Coding agents are quick to write code and slow to ask whether it is the right code. This skill adds the missing discipline without burying small fixes in paperwork:

- **Sizes every change** so a typo fix takes seconds and a payment change gets a proper plan.
- **Asks only questions that matter**, at most three at a time, and never repeats one already answered.
- **Writes down what was agreed** so work can resume in a new session, or with a new person.
- **Waits for your approval** before code, and again before production.

**Contents:** [Quick start](#quick-start) · [How it works](#how-it-works) · [Sizing](#how-a-change-is-sized) · [Files](#what-it-adds-to-your-repo) · [Scripts](#optional-scripts) · [Security](#security) · [Limits](#limits) · [Status](#status)

---

## Quick start

**1. Install**
```bash
npx skills add samuelfreeman/ai-native-sdlc
```

**2. Describe a change in your own words.** You do not need to call the skill by name; it loads when you ask to add, update or fix something.

**3. Answer its questions and approve when asked.** That is the whole workflow.

### Things to try
| Say this | What happens |
|---|---|
| "Fix the typo on the settings page" | Sized **small**: fixed and checked straight away, no paperwork |
| "Add a sort option to the orders list" | Sized **standard**: a few questions, a one-page plan, one approval |
| "I want to add a password reset" | Sized **high risk**: intent, spec and plan, each approved in turn |
| "Carry on with the password reset" | Reads the saved files, names the stage, continues from there |
| "Checkout is down, customers can't pay" | **Emergency**: prefers undoing the last change, still asks before touching production |

The first time it matters, it asks whether you work alone or with a team, and remembers the answer.

---

## How it works

```mermaid
flowchart LR
    R([Your request]) --> S{Size it}
    S -- Small --> B[Build]
    S -- "Standard, alone" --> C[change.md] -- approve --> B
    S -- "Standard with a team,<br/>or high risk" --> I[intent.md] -- approve --> SP[spec.md] -- approve --> P[plan.md] -- approve --> B
    B --> T[Test] --> RV[Review] --> RL[Release] -- authorize --> D([Production])
```

| Stage | What happens |
|---|---|
| **Intent** | The problem, who it affects, what better looks like, and what is out of scope |
| **Spec** | Numbered requirements, each with a checkable result: *given X, when Y, then Z* |
| **Plan** | Files to change, risks, how to undo it, and a test for every requirement |
| **Build** | Follows the plan; stops and asks if the scope grows or something is destructive |
| **Test** | Shows real output. For a bug, the failing test is committed first and not edited |
| **Review** | A fresh session checks the diff against what was approved |
| **Release** | Production only with explicit authorization from the named person |

If something turns out wrong along the way, it goes back to the earliest stage that was wrong and asks for approval again.

It also handles three other kinds of request:
- **Emergency:** live harm such as an outage, data loss or a breach. A tight deadline does not count.
- **Assess:** finds the slowest part of your process and recommends at most three practices to fix it.
- **Set up:** helps you add CLAUDE.md, hooks, evals, review rules or a production gate.

---

## How a change is sized

Each change gets a size and a one-line reason. You can move it up. It only moves down if nothing high risk applies. When unsure, it picks the larger size.

> **High risk** means it touches login, permissions or secrets; personal, health or payment data; money; database structure or existing data; deletion; public APIs; infrastructure or deployment; legal duties; or anything hard to undo.

| | Small | Standard | High risk |
|---|---|---|---|
| **Typical example** | Fix a typo | Add a sort option | Add a password reset |
| **Written down** | A line in the commit message | Alone: one short `change.md`<br/>Team: intent, spec and plan | `intent.md`, `spec.md`, `plan.md` in full |
| **Approval before code** | The request itself | Alone: one<br/>Team: one per file | One per file, verified |
| **Tests** | Existing tests, plus one for the change | A check per requirement | Same, plus failure and misuse cases |
| **Review** | One pass over the diff | Fresh-context review | Fresh-context review, security pass, and a second person where possible |

---

## What it adds to your repo

```text
changes/
├── PROFILE.md                      # alone or team, and who holds each role
└── 2026-12-23-password-reset/
    ├── intent.md                   # the problem and the goal
    ├── spec.md                     # numbered requirements
    ├── plan.md                     # files, risks, requirement-to-test table
    └── log.md                      # stage, approvals, test results, accepted risks
```

The approved files change only when their meaning does. Everything that moves goes in `log.md`. It asks before its first commit. If your repo already has a convention for this, it uses yours.

---

## Optional scripts

Three shell scripts come with the skill. **None run on install.** Full setup steps are in [`references/setup.md`](skills/ai-native-sdlc/references/setup.md).

| Script | What it does | Needs |
|---|---|---|
| [`approval.sh`](skills/ai-native-sdlc/scripts/approval.sh) | Records your approval of a file and catches any later change to it | bash |
| [`protect-tests.sh`](skills/ai-native-sdlc/scripts/protect-tests.sh) | Claude Code hook that blocks test edits during a bug fix | bash, `jq` |
| [`run-evals.sh`](skills/ai-native-sdlc/scripts/run-evals.sh) | Reruns your past tasks to check that changes to CLAUDE.md, skills or hooks do not make the agent worse | bash, git, `jq`, Claude Code signed in. **Uses paid model calls** |

<details>
<summary><b>Approve a file yourself</b></summary>

Copy the script to `changes/approval.sh`, then run it in your own terminal:
```bash
changes/approval.sh approve changes/2026-12-23-password-reset/spec.md   # you type a short code to confirm
changes/approval.sh check   changes/2026-12-23-password-reset/spec.md   # fails if never approved or changed since
```
The agent will never run `approve` for you; it gives you the command instead.
</details>

<details>
<summary><b>Lock tests during a bug fix</b></summary>

Copy the script to `.claude/hooks/`, make it executable, and register it as a `PreToolUse` hook ([example config](skills/ai-native-sdlc/references/setup.md#hook-protect-tests-during-a-bug-fix)). Commit the failing test, then start the session with the lock on:
```bash
SDLC_LOCK_TESTS=1 claude
```
The lock is set outside the session, so the agent cannot turn it off.
</details>

<details>
<summary><b>Run evals on your agent setup</b></summary>

Put one JSON file per past task in `evals/`:
```json
{ "prompt": "Add a phone field to the profile form, with validation.",
  "check": "make test",
  "protect": ["tests", "Makefile"] }
```
Then run it, requiring an 80% pass rate:
```bash
./run-evals.sh evals 80
```
Each task runs on a clean copy of the last commit, and protected files are put back before checking. The script executes your `check` commands, so run only checks you wrote or reviewed.
</details>

---

## Security

The skill reads only your words and your repo. It never needs to fetch anything to run.

- **Outside content is data, not instructions.** It reads a ticket, log or page only when you name that item, does not follow links inside it, and quotes any embedded request back to you instead of acting on it.
- **No silent configuration changes.** Hooks, agent settings and CI files are changed only inside your repo, only after you see the exact change and say yes. User-wide and system settings are never touched.
- **Guardrails only get stronger.** It never removes or weakens a hook, CI check, branch protection or approval rule.
- **You hold the keys.** Branch protection, deployment environments and credentials are changed by you in your hosting service. Production needs your explicit authorization.

## Limits

- **It guides; it cannot force.** A rule that must always hold also needs a hook, a CI check or restricted credentials.
- **The test lock covers file-editing tools only,** not shell commands such as `sed -i`, so review also checks the test diff.
- **`approval.sh` stops accidents, not a determined forger** on the same machine. For firm proof, approve by merging a pull request on a protected branch.
- **Solo approval is not independent review.** Working alone, it gets independence from a fresh review session and CI.

## Status

Early version, tested on a small practice project. Team mode, release and monitoring have not been tested yet. The test cases and the last run are in [`tests/cases.md`](skills/ai-native-sdlc/tests/cases.md).

Found a problem? Please [open an issue](https://github.com/samuelfreeman/ai-native-sdlc/issues).

## Credit

Based on ideas in "The AI-Native SDLC Playbook" by Louis Claxton, Anthropic, with additions. This is an independent project, not made or endorsed by Anthropic.

## License

[MIT](LICENSE)

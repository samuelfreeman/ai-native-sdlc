# Set up a practice

1. Check the prerequisites below and say what is missing.
2. Read the repo and existing process.
3. Draft from real project details. Show the user the exact files and lines that would change, and how to undo them. Write them only after a clear yes.
4. Test it, including a case it should block.
5. Say who approves it, where it is logged and how it is measured.

Follow "Configuration and production" in SKILL.md throughout: changes stay inside this repo, merge with what is there, and never weaken an existing hook, check or protection. Settings in the hosting service, such as branch protection and deployment environments, are changed by the user.

| Practice | What it is | Needs first |
|---|---|---|
| Capture intent | Agreed intent.md | none |
| CLAUDE.md | About a page: commands, conventions, repeat mistakes | none |
| Plan mode | Approved plan before code changes | none |
| Feedback loop | One command each for test, build and lint | none |
| Hooks | Scripts that allow, ask or block | none |
| Skills | Policies as SKILL.md with a named owner | CLAUDE.md helps |
| Requirements and design | intent.md to spec.md | intent, skills |
| Parallel sessions, subagents | Worktrees and scoped helpers | CLAUDE.md |
| Evals in CI | Real tasks rerun when agent configuration changes | CLAUDE.md, feedback loop |
| PR review | REVIEW.md passes; a person still approves | CLAUDE.md |
| CI/CD | Sandboxed agent that stops at the production gate | PR review, hooks |
| Closing the loop | Monitoring starts a read-only Claude session that drafts intent.md for a person to review. Alert text is treated as data | intent, PR review, hooks, CI/CD |

# Examples

Starting points to adapt, not to paste blindly. Ask the user to check them against the current Claude Code documentation on settings and hooks.

## CLAUDE.md
Run `/init`, then cut to about a page.
```markdown
# <Project>
## Commands
- Test: <command> (healthy output: <example>)
- Build: <command>
- Lint: <command>
## Conventions
## Architecture
## Things Claude gets wrong
## Verifying your work
Run test, build and lint before reporting a task done, and show the output.
If a test fails, fix the code, not the test.
```
Add a correction when the same mistake happens twice. Remove stale lines.

## Hook: protect tests during a bug fix
With the user's approval, copy this skill's `scripts/protect-tests.sh` to the project's `.claude/hooks/` and make it executable. It needs `jq`. Add this to the project's `.claude/settings.json` (never the user-wide one), merging with what is there and keeping every existing hook:
```json
{
  "hooks": {
    "PreToolUse": [
      {
        "matcher": "Edit|Write|MultiEdit|NotebookEdit",
        "hooks": [
          { "type": "command", "command": "\"${CLAUDE_PROJECT_DIR}\"/.claude/hooks/protect-tests.sh" }
        ]
      }
    ]
  }
}
```
1. Write and commit the failing test.
2. The user starts the fix session with `SDLC_LOCK_TESTS=1 claude`. The lock is set outside the session so the agent cannot turn it off.
3. Adjust the path patterns in the script to match the project.

**Limit:** it covers the file-editing tools, not shell commands such as `sed -i`. So also check in review that `git diff <test-commit> -- <test paths>` is empty.

## Production gate
Do not rely on a hook that searches commands for words like "deploy": rewording gets round it. Put the gate where the agent has no control. The user makes these changes in their hosting service; give them the steps:
- Give the agent no production credentials.
- Deploy only from CI, through a protected environment that waits for a named person. In GitHub Actions this is an environment with required reviewers; check that the plan and repo type support it.
- Alone: name yourself as the reviewer, and make sure self-review is not blocked for that environment.
- Block direct pushes to the main branch and require CI checks to pass. For a team, also require code owner approval.

The user tests it with a deployment that changes nothing, such as a dry run, and confirms it stops at the approval step. The agent does not attempt a deployment to test the gate.

## REVIEW.md
```markdown
# Review instructions
## Passes
- Bugs: logic errors, edge cases, regressions
- Security: access checks, injection, secrets or personal data in logs
- Fit: matches spec.md and plan.md; every requirement has a passing check
## Important means
Breaks behaviour, leaks data or breaks a rule. Style is a nit.
## Limits
At most five nits; count the rest. Skip generated files and anything CI enforces.
```
Alone: run this in a fresh session, giving it only the artifacts and the diff.

## Evals for agent configuration
Use these to check that changes to CLAUDE.md, skills or hooks do not make the agent worse. Start with five real past tasks and grow towards 20 to 50.

One file per task in `evals/`:
```json
{ "prompt": "Add a phone field to the profile form, with validation.",
  "check": "make test",
  "protect": ["tests", "Makefile"] }
```
- **check** decides pass or fail. It must fail before the agent starts, or the task proves nothing. For work where nothing should change, such as a refactor, add `"passes_before": true`.
- **protect** lists everything the check relies on: tests, their settings and the build file. The runner puts these back to the committed version before checking, so the agent cannot pass by editing them. Use `[]` only if the check relies on no files in the repo.

With the user's approval, copy `scripts/run-evals.sh` into the project. The user runs `./run-evals.sh evals 80` (80 is the pass rate needed). It needs `git`, `jq` and Claude Code signed in, and it uses paid model calls. Each task runs on a clean copy of the last commit, so commit configuration changes first.

Run only checks you wrote or reviewed, because the script executes them. In CI, run it on configuration changes and on a schedule, with a spending limit and in a sandbox.

## Verified approvals
`scripts/approval.sh` lets a person approve a file in a way the agent does not do for them. With the user's approval, copy it to `changes/approval.sh`.
- The person runs `changes/approval.sh approve <file>` in their own terminal and types the word shown. It records the file's fingerprint, their name and the date.
- Anyone can run `changes/approval.sh check <file>`. It fails if the file was never approved or has changed since.

**Limit:** this stops accidents and shortcuts, not a determined forger with access to the same computer. For firm proof, approve by merging a pull request on a protected branch, using an account the agent cannot use.

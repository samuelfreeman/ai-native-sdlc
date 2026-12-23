# Set up a practice

1. Check the prerequisites below and say what is missing.
2. Read the repo and existing process.
3. Draft from real project details. Show the exact files and lines, where they go and how to undo them. Project documents such as CLAUDE.md and REVIEW.md may be written after a clear yes. The user puts hooks, agent settings and CI files in place.
4. Give the user a way to test it, including a case it should block.
5. Say who approves it, where it is logged and how it is measured.

Follow "What the user does, not the agent" in SKILL.md throughout.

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
| Closing the loop | An alert reaches a person, who opens a new intent with what it showed | intent, PR review, hooks, CI/CD |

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
The user copies this skill's `scripts/protect-tests.sh` to the project's `.claude/hooks/`, makes it executable, and adds this to the project's `.claude/settings.json`, keeping what is already there. It needs `jq`.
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
Use these to check that changes to CLAUDE.md, skills or hooks do not make the agent worse. Start with five real past tasks and grow towards 20 to 50. Write down, for each:
- **Prompt:** the task, as it was asked.
- **Check:** the command that decides pass or fail. It must fail before the agent starts, or the task proves nothing.
- **Protected files:** everything the check relies on, such as tests and the build file.

This skill does not include a runner, because evals run code an agent has just written. The user sets one up in a disposable container or CI job that has no production access or personal files, has a spending limit, and holds only the model key it needs. For each task: start from a clean copy, run the agent, put the protected files back to the committed version, then run the check.

## Verified approvals
`scripts/approval.sh` lets a person approve a file in a way the agent does not do for them. The user copies it to `changes/approval.sh`.
- The person runs `changes/approval.sh approve <file>` in their own terminal and types the word shown. It records the file's fingerprint, their name and the date.
- Anyone can run `changes/approval.sh check <file>`. It fails if the file was never approved or has changed since.

**Limit:** this stops accidents and shortcuts, not a determined forger with access to the same computer. For firm proof, approve by merging a pull request on a protected branch, using an account the agent cannot use.

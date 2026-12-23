# Templates

Drop sections that do not apply. For standard changes, a few lines per section is enough. Names and facts in the examples are invented; never copy them into real work.

## changes/PROFILE.md
```markdown
# Project profile
Mode: alone | team
Product owner:
Code owner:
Release manager:
Commands: test / build / lint
Rules (security, compliance, brand, UX): where they live, or "none, using skill baseline"
Source of truth: repo (other tools link here)
Updated: YYYY-MM-DD
```

## intent.md
```markdown
# Intent: <title>
Author: | Date: | Size: small / standard / high risk (reason)
## Problem
## Today (updates and bugs)
## Proposed outcome
## How we will know it worked
## Affected users and systems
## Out of scope, and what must not change
## Constraints
## Assumptions
## Open questions
```

Example of a good problem and outcome:
> **Problem:** Customers who forget their password must email support, and wait about a day.
> **Outcome:** They can reset it themselves in under five minutes.
> **How we will know:** Password emails to support fall by at least 80% within a month.

Too vague: "Improve the login experience."

## spec.md
```markdown
# Spec: <title>
Intent: <link and commit>
## Requirements
- R1: given <situation>, when <action>, then <checkable result>
## Design
## Data and access
## Errors and edge cases
## Effects on existing users
## Concerns
| Concern | Options | Recommendation | Who decides | Decision |
## Open questions
```

Example requirements:
> - R1: given a registered email, when a reset is requested, then a single-use link valid for 30 minutes is sent.
> - R2: given an unregistered email, when a reset is requested, then the same message is shown as for R1.

## plan.md
```markdown
# Plan: <title>
Spec: <link and commit>
## Files that change
## Order of work
## What could break
## How to undo it
## Proof
| Requirement | Test or check |
```

## change.md (standard change, working alone)
```markdown
# Change: <title>
Author: | Date: | Size: standard (reason)
## What and why
Problem, who is affected, what happens today, outcome, how we will know.
## Out of scope, and what must not change
## Requirements
| ID | Given, when, then | Test or check |
## Plan
Files that change, in order. What could break. How to undo it.
## Assumptions and open questions
```
Aim for one page.

## log.md
```markdown
# Log: <title>
Stage: intent | spec | plan | build | test | review | release | monitor | done
Next step:
## Approvals
| File | Commit or version | Approved by | Role | How (chat, recorded by Claude / pull request / approval.sh) | Date |
## Results
| Requirement | Pass or fail | Evidence |
## Departures from the plan
## Accepted risks
| Risk | Accepted by | Date | Review on |
## Notes
```

Keep Stage and Next step current: they are how a new session picks up the work.

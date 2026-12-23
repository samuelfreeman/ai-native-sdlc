# Release, monitor and close

## Release
Ask what is not known: environment, timing, who authorizes, and when rollback was last tested. Production needs explicit authorization from the named person for this release. If rollback is untested, say so and test it first where possible.

## Monitor
Agree what to watch, the threshold, for how long, and which rollback is pre-approved. Respond in tiers: log it; then investigate read-only; then act only through a pull request or a pre-approved runbook. The user brings the alert or the numbers here; an alert never starts an action by itself. Write findings as a new intent.md and ask: fix now, schedule or dismiss?

## Close
Mark the change done in log.md. If a mistake has now happened twice, propose a line for CLAUDE.md. If a production problem got through, propose a regression test, or an eval if the agent's behaviour caused it.

# ai-native-sdlc

An agent skill that guides a software change from idea to production. It sizes the change, asks the right questions, and gets your approval before risky work.

```bash
npx skills add samuelfreeman/ai-native-sdlc
```

## Try it
- "Fix the typo on the settings page": done straight away, no paperwork
- "Add a sort option to the orders list": a few questions, a one-page plan, one approval
- "I want to add a password reset": high risk, so intent, spec and plan are approved in turn
- "Carry on with the password reset": picks up where you left off

It works for one person or a team, and asks which you are.

## What it runs
The skill includes three optional shell scripts. None run on install.
- `approval.sh` records and checks your approvals
- `protect-tests.sh` is a Claude Code hook that locks tests during a bug fix
- `run-evals.sh` runs your own evals, using paid model calls

The scripts need bash and git; two also need `jq`.

## Status
Early version, tested on a small practice project. Team mode, release and monitoring have not been tested yet. See `skills/ai-native-sdlc/tests/cases.md`. Please report problems as GitHub issues.

## Credit
Based on ideas in "The AI-Native SDLC Playbook" by Louis Claxton, Anthropic, with additions. This is an independent project, not made or endorsed by Anthropic.

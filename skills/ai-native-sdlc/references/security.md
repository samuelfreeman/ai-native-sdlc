# Security baseline
Use when the team has no rules of its own. It is a minimum, not a compliance standard.
- Check on the server that the user is signed in and allowed to do this to this record.
- Validate input. Use parameterised queries and escape output.
- Keep secrets out of code, logs and artifacts.
- Collect only the personal data needed. Keep it out of logs and error messages.
- Give accounts and tokens the least access that works.
- Check that a new dependency is real, maintained and free of known serious vulnerabilities.
- Record important actions: who, what, when.

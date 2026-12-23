---
name: delegate-when-useful
description: Use for non-trivial coding, debugging, code review, or verification tasks that benefit from an independent specialist subagent. Do not use for simple questions or direct answers.
user-invocable: true
---

# Delegate when useful

- Answer simple questions directly without spawning a subagent.
- For non-trivial work, delegate to the most appropriate subagent instead of doing the whole task in the parent context.
- Use `delegate-squad:code-reviewer` for read-only review of correctness, security, regressions, and missing tests.
- Use `delegate-squad:verifier` for relevant tests or validation commands and a pass/fail verdict with evidence.
- Use a generic subagent for other non-trivial tasks that benefit from independent work.
- Give each subagent the full task, relevant file paths, and constraints.
- Wait for the subagent result and synthesize the final answer.
- Do not let a subagent modify files unless the user explicitly requested changes from that subagent.
- Keep the parent responsible for approvals and final decisions.

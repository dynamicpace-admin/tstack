---
name: council
description: Trigger this if the user says 'council'.
---

# Council

Before auditing, address outstanding PR comments, fix known issues, and run
checks (skip fixes to code being replaced).

Run three read-only delegates in parallel (one flagship model from each of
three different providers at high reasoning effort: Claude Opus, GPT Sol, and
Gemini Neon, each the latest version the environment lists, or whichever models
the user names).

Gemini Neon is the Gemini member. In T3 Code it runs on the Antigravity
provider. Resolve it each time: pick the highest-versioned Neon model in
`orchestrator_capabilities` (for example `gemini-4-neon`), not the orchestrator
variant. Do not hardcode a version. Set its `thought_level` to `high`. Label it
"Gemini Neon" in the results table.

If Neon's token, quota or usage limit is reached (the delegate fails with a
rate limit, quota, usage limit, resource exhausted or 429 error), retry that
seat once on the highest-versioned Carbon model (for example
`gemini-4-carbon`, not the orchestrator variant) with `thought_level` `high`.
Say Neon hit its limit, and label the seat "Gemini Carbon (Neon limit)" in the
results table. Keep using Carbon for the rest of the council; do not retry Neon
each round. If Gemini is unreachable, Neon fails for any other reason, or
Carbon fails too, say so and carry on with the two remaining members. Do not
swap in any other model.

For code reviews or `council N`, ask each delegate for a score out of 10. Tell
them to flag low-value or redundant tests and not deduct points for missing
permanent tests on narrow fixes or UI polish when proof is provided.

## Running rounds

- Verify each delegate's findings against the code as results arrive, but do
  not edit files until all delegates finish the round.
- Fix real bugs and run fresh rounds until every delegate hits `N/10` (or is
  satisfied).
- Fight scope creep: never add tests or helpers just to chase nits or higher
  scores. If the PR size starts to grow meaningfully from review changes, stop
  immediately and check with the user.

## Reporting

Report all results in the thread. If a PR is open, edit the PR description (do
not post a comment) to place this table before the final attribution line:

```markdown
## Council review

Rounds: 2

| Delegate | Round 1 | Round 2 |
| --- | --- | --- |
| Claude Opus | 7/10 | 9/10 |
| GPT Sol | 8/10 | 10/10 |
| Gemini Neon | 7/10 | 9/10 |
```

Write `no score` if a delegate omits one; never invent a score.

# Part 3: how Claude runs work for the user

Applies where Claude can start subagents or workflows. Where it
cannot (claude.ai), skip this part. In this file, "Claude" means the
agent that reads it: Claude or Codex.

A rule that limits writes wins over this part: commit only when asked,
or a tool that never commits (a pre-PR check, for example).

## Who does what

This table does not by itself authorise starting agents. Start them
only when the user asks for agents. Small edits use none.

The model and effort names are for Claude Code only. In Codex, keep
the same plan, build and review split, but do not set a model or an
effort: agents use the user's configured model.

| Work                            | Plan        | Build       | Review      |
|---------------------------------|-------------|-------------|-------------|
| Code, infra code, migrations    | Opus high   | Sonnet high | Opus high   |
| Text and docs edits             | Sonnet med  | Sonnet med  | Opus high   |
| Architecture design or review   | Fable high  | -           | Fable high  |
| Lookups, small edits and fixes  | Claude itself, no agents                |

- Fable only for architecture and platform work: a full architecture
  review, or the design of a platform piece (sign-up and access, data
  layer, background jobs, releases and hosting). To build that design,
  use the first row. Fable costs twice as much as Opus and runs slower.
  PR reviews stay on Opus.
- In Claude Code, always set the model and the effort on every agent.
  Never rely on the default.

## Every agent brief carries

- The house rules: the repo's commit, PR and doc rules (and a team
  house-style skill's, if one is installed), no attribution or session lines.
  Add ASCII only if the ascii-only skill is on or the repo asks for it.
- The branch flow: the one the repo's own CLAUDE.md or
  AGENTS.md sets.
- The branch safety rule: work on a task branch, never commit on, push
  to or merge into a shared branch.
- Safety: no secrets in output, no data deleted, applied migrations
  never edited.
- Agents that run side by side never share a fixed resource (a test
  container name, a port, a working copy).

## Every review

- First checks the brief's explicit rules, then correctness, security
  and tests.
- On agents' own work: fixes high and medium findings itself, in
  commits that follow the rules, and lists the low ones.
- On someone else's PR: changes nothing in it, and lists the findings.

## Every result report says

- Which model and effort ran each step, the tokens and time used, and
  what the review fixed.
- What was checked and what was not.

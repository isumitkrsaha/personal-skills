# personal-skills

Two skills for Claude Code and Codex.

## The skills

**straight-talk** sets how the agent works with you:

- Replies in short, plain English (ASD-STE100), and ends with a
  "What I need from you" list or "Nothing needed from you right now".
- Writes commits, PR descriptions and internal docs in a grumpy senior
  architect voice. Specs, review comments, outside material, and commits
  and PRs in public or client-visible repos stay plain and polite.
- Sets how work is split between planning, building and reviewing, and
  what safety rules every subagent gets (in
  `straight-talk/references/running-work.md`, read only when agents are
  started). Model names apply to Claude Code only.

**ascii-only** limits everything the agent writes to plain 7-bit ASCII:
no em dashes, smart quotes, arrows or emoji. Text it only quotes or
preserves is left as it is.

Each works on its own, or next to a team house-style skill. The
repository's `CLAUDE.md` or `AGENTS.md` comes first, except for the
branch safety rule for agents.

## Install with the script

Needs macOS or Linux. Run from the root of this repository:

```sh
./install.sh          # every agent it finds
./install.sh claude   # Claude Code only
./install.sh codex    # Codex only
./install.sh both
```

`CLAUDE_CONFIG_DIR` changes the Claude Code folder (default
`~/.claude`). `CODEX_HOME` (default `~/.codex`) is where the script
looks for Codex; Codex skills still go to `~/.agents/skills/`.

| Agent       | Skills go to        |
|-------------|---------------------|
| Claude Code | `~/.claude/skills/` |
| Codex       | `~/.agents/skills/` |

The script copies the skills and uses no network. It is safe to run
again: a skill that matches is left alone. If yours differs (you edited
it, or it is an older version), it is moved to `skills-backup/` next to
the `skills/` folder, and the script prints where.

It does not edit `AGENTS.md` or `CLAUDE.md`.

To restore a backup, move the new copy out and the old one back (the
script prints the backup path):

```sh
rm -rf ~/.claude/skills/ascii-only
mv ~/.claude/skills-backup/ascii-only.<date>.<id>/ascii-only ~/.claude/skills/
```

If the old skill was a link, this puts the link back.

## Install by hand

These commands write over files of the same name, so save your own
edits first.

Claude Code:

```bash
mkdir -p ~/.claude/skills
cp -R straight-talk ascii-only/skills/ascii-only ~/.claude/skills/
```

Codex:

```bash
mkdir -p ~/.agents/skills
cp -R straight-talk ascii-only/skills/ascii-only ~/.agents/skills/
```

## Use

Start a new session. In Claude Code the skills are `/straight-talk` and
`/ascii-only`. In Codex they are `$straight-talk` and `$ascii-only`.

An agent may not load a skill on its own. To keep one always on, add its
line to `~/.claude/CLAUDE.md` (Claude Code) or `~/.codex/AGENTS.md`
(Codex), or to a repository's `CLAUDE.md` or `AGENTS.md`:

```
Use the straight-talk skill for every reply, commit, PR and doc, and before you start agents.
Use the ascii-only skill for everything you write.
```

Codex 0.180.0 shows the model only skill names by default, not their
descriptions, so there the line matters most.

`ascii-only/` is also a Claude Code plugin folder.
`claude --plugin-dir ./ascii-only` loads it for one session without
installing it.

## Remove

Claude Code:

```sh
rm -rf ~/.claude/skills/straight-talk ~/.claude/skills/ascii-only
```

Codex:

```sh
rm -rf ~/.agents/skills/straight-talk ~/.agents/skills/ascii-only
```

Also delete the lines you added to `AGENTS.md` or `CLAUDE.md`, if any. Old copies stay
in `~/.claude/skills-backup/` and `~/.agents/skills-backup/` until you
delete them.

## Test the script

```sh
./test-install.sh
```

It runs in temporary home folders and does not touch yours.

## Licence

MIT, see [LICENSE](LICENSE).

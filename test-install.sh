#!/bin/sh
# Test install.sh in throwaway HOME folders (with spaces in the path).
set -eu
unset CDPATH
repo=$(cd "$(dirname "$0")" && pwd)
top=$(mktemp -d "${TMPDIR:-/tmp}/skills test.XXXXXX")
trap 'rm -rf "$top"' EXIT

run() { h=$1; shift; env -i PATH=/usr/bin:/bin HOME="$h" /bin/sh "$top/repo copy/install.sh" "$@"; }
fail() { echo "FAIL: $*" >&2; exit 1; }

mkdir -p "$top/repo copy"
cp -R "$repo/install.sh" "$repo/straight-talk" "$repo/ascii-only" "$top/repo copy/"

h="$top/home both"; mkdir -p "$h"
run "$h" both >/dev/null
for d in .claude .agents; do
  for s in straight-talk ascii-only; do
    [ -f "$h/$d/skills/$s/SKILL.md" ] && [ ! -L "$h/$d/skills/$s" ] || fail "$d $s not copied"
  done
done
for d in .claude .agents; do
  [ -f "$h/$d/skills/straight-talk/references/running-work.md" ] || fail "$d reference not copied"
done
[ ! -e "$h/.codex/AGENTS.md" ] && [ ! -e "$h/.claude/CLAUDE.md" ] || fail "wrote a rules file"

out=$(run "$h" both)
[ "$(echo "$out" | grep -c '^up to date')" = 4 ] || fail "second run not a no-op"
[ ! -e "$h/.claude/skills-backup" ] || fail "second run made a backup"

echo mine >>"$h/.claude/skills/ascii-only/SKILL.md"
echo note >"$h/.claude/skills/ascii-only/notes.md"
run "$h" claude >/dev/null
grep -qx mine "$h"/.claude/skills-backup/ascii-only.*/ascii-only/SKILL.md || fail "edit not backed up"
[ -f "$(echo "$h"/.claude/skills-backup/ascii-only.*/ascii-only/notes.md)" ] || fail "added file not backed up"
diff -r "$repo/ascii-only/skills/ascii-only" "$h/.claude/skills/ascii-only" >/dev/null || fail "not reinstalled"
[ "$(ls -A "$h/.claude/skills" | wc -l)" -eq 2 ] || fail "extra folder in skills"

h="$top/home link"; mkdir -p "$h/.claude/skills" "$h/dev skill"
echo dev >"$h/dev skill/SKILL.md"
ln -s "$h/dev skill" "$h/.claude/skills/ascii-only"
out=$(run "$h")
echo "$out" | grep -qxF "it was a link to: $h/dev skill" || fail "link target not printed"
[ "$(cat "$h/dev skill/SKILL.md")" = dev ] || fail "wrote through a symlink"
[ ! -L "$h/.claude/skills/ascii-only" ] || fail "symlink still installed"
[ ! -e "$h/.agents" ] || fail "default installed Codex without Codex"

h="$top/home codex"; mkdir -p "$h/.codex"
run "$h" >/dev/null
[ -d "$h/.agents/skills/straight-talk" ] && [ ! -e "$h/.claude" ] || fail "default for Codex only"

h="$top/home old"; mkdir -p "$h/.codex/skills/ascii-only"
out=$(run "$h" codex 2>&1)
echo "$out" | grep -qF "older copy is at $h/.codex/skills/ascii-only" || fail "no warning for old copy"

# A mv that fails on the last step, after leaving a partial folder.
mkdir -p "$top/bin"
cat >"$top/bin/mv" <<'END'
#!/bin/sh
case $1 in */.skill-install.*) mkdir "$2"; exit 1 ;; esac
exec /bin/mv "$@"
END
chmod +x "$top/bin/mv"
h="$top/home fail"; mkdir -p "$h/.claude/skills/straight-talk"
echo old >"$h/.claude/skills/straight-talk/SKILL.md"
if env -i PATH="$top/bin:/usr/bin:/bin" HOME="$h" /bin/sh "$top/repo copy/install.sh" claude >/dev/null 2>&1; then
  fail "failed move should stop"
fi
[ "$(cat "$h/.claude/skills/straight-talk/SKILL.md")" = old ] || fail "old skill not restored"
[ "$(ls -A "$h/.claude/skills")" = straight-talk ] || fail "extra files after failure"
[ -z "$(ls -A "$h/.claude/skills-backup")" ] || fail "empty backup folder left"
[ -z "$(find "$h" -name '.skill-install.*')" ] || fail "temp folder left"

h="$top/home none"; mkdir -p "$h"
if run "$h" >/dev/null 2>&1; then fail "no agent should stop"; fi
if run "$h" cluade >/dev/null 2>&1; then fail "bad argument should stop"; fi
[ -z "$(ls -A "$h")" ] || fail "wrote files on error"

echo "all install tests passed"

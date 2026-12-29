#!/bin/sh
# Copy the skills in this repo into Claude Code and/or Codex.
# Usage: ./install.sh [claude|codex|both]
set -eu
unset CDPATH
src=$(cd "$(dirname "$0")" && pwd)

usage() { echo "usage: $0 [claude|codex|both]" >&2; exit 2; }
[ $# -le 1 ] || usage

claude_home=${CLAUDE_CONFIG_DIR:-$HOME/.claude}
codex_home=${CODEX_HOME:-$HOME/.codex}
claude=0 codex=0
case ${1-} in
  claude) claude=1 ;;
  codex) codex=1 ;;
  both) claude=1 codex=1 ;;
  "")
    if command -v claude >/dev/null 2>&1 || [ -d "$claude_home" ]; then claude=1; fi
    if command -v codex >/dev/null 2>&1 || [ -d "$codex_home" ]; then codex=1; fi
    if [ $claude$codex = 00 ]; then
      echo "Found neither Claude Code nor Codex. Name one: claude, codex or both." >&2
      exit 1
    fi ;;
  *) usage ;;
esac

tmp= backup= dest= name= moving=0
# Runs on every exit: put the old skill back after a failed move, drop temp folders.
cleanup() {
  if [ $moving = 1 ]; then
    rm -rf "$dest"
    if [ -n "$backup" ] && mv "$backup/$name" "$dest"; then
      echo "install failed, restored: $dest" >&2
    fi
  fi
  if [ -n "$backup" ]; then rmdir "$backup" 2>/dev/null || :; fi
  if [ -n "$tmp" ]; then rm -rf "$tmp"; fi
}
trap cleanup EXIT
trap 'exit 1' HUP INT TERM

# install_skill <source folder> <skills folder>
install_skill() {
  name=$(basename "$1")
  dest=$2/$name
  link=
  if [ -L "$dest" ]; then link=$(readlink "$dest"); fi
  if [ -e "$dest" ] && diff -r -x .DS_Store "$1" "$dest" >/dev/null 2>&1; then
    echo "up to date: $dest${link:+ (a link to $link)}"
    return
  fi
  # Copy first, so a failed copy leaves the old skill in place.
  # Staging and backups sit outside the skills folder, or they would load as skills.
  tmp=$(mktemp -d "$(dirname "$2")/.skill-install.XXXXXX")
  cp -R "$1" "$tmp/$name"
  if [ -e "$dest" ] || [ -n "$link" ]; then
    mkdir -p "$(dirname "$2")/skills-backup"
    backup=$(mktemp -d "$(dirname "$2")/skills-backup/$name.$(date +%Y%m%d-%H%M%S).XXXXXX")
    mv "$dest" "$backup/"
    echo "yours differed, moved to: $backup/$name"
    if [ -n "$link" ]; then echo "it was a link to: $link"; fi
  fi
  moving=1
  mv "$tmp/$name" "$dest"
  moving=0
  rmdir "$tmp"
  tmp= backup=
  echo "installed: $dest"
}

install_into() {
  mkdir -p "$1"
  install_skill "$src/straight-talk" "$1"
  install_skill "$src/ascii-only/skills/ascii-only" "$1"
}

if [ $claude = 1 ]; then install_into "$claude_home/skills"; fi
if [ $codex = 1 ]; then
  install_into "$HOME/.agents/skills"
  for s in straight-talk ascii-only; do
    old=$codex_home/skills/$s
    if [ -e "$old" ] && ! [ "$old" -ef "$HOME/.agents/skills/$s" ]; then
      echo "warning: an older copy is at $old. Codex may load it too. Remove it." >&2
    fi
  done
  echo
  echo "Optional: to have a skill on in every Codex session, add its line"
  echo "to $codex_home/AGENTS.md:"
  echo
  echo "  Use the straight-talk skill for every reply, commit, PR and doc, and before you start agents."
  echo "  Use the ascii-only skill for everything you write."
fi

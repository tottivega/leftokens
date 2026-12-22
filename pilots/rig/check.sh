#!/usr/bin/env bash
# check.sh : the checks every pull request must pass. Run it yourself before sending one: bash pilots/rig/check.sh
cd "$(git -C "$(dirname "$0")" rev-parse --show-toplevel)" || exit 1
fail=0
say() { echo "FAIL: $1"; fail=1; }

# 1. Scripts parse.
for f in $(git ls-files 'pilots/*.sh') pilots/leftokens pilots/rig/bin/box; do
  bash -n "$f" || say "$f does not parse"
done
for f in $(git ls-files 'pilots/*.py'); do
  python3 -m py_compile "$f" || say "$f does not compile"
done
if command -v shellcheck >/dev/null; then
  shellcheck -S error $(git ls-files 'pilots/*.sh') pilots/leftokens pilots/rig/bin/box || say "shellcheck found errors"
fi

# 2. Nothing private is tracked.
if git ls-files | grep -E '^(me/|pilots/runs/|pilots/logs/)' >/dev/null; then
  say "files from me/, pilots/runs/ or pilots/logs/ are tracked"
fi
if git ls-files | grep -E '(^|/)\.env' >/dev/null; then
  say "an .env file is tracked"
fi
if git grep -nIE '(/home/[a-z][a-z0-9_-]+/|/Users/[A-Za-z][A-Za-z0-9_-]+/|sk-ant-[A-Za-z0-9]|gh[pousr]_[A-Za-z0-9]{20})' -- . ':!pilots/rig/check.sh' ':!docs/showcase/*/metacat.html'; then
  say "a personal path or a key is in a tracked file (see the lines above)"
fi

# 3. Every brief is usable: it names its commission, and any <<token>> is one the runner knows how to fill.
for f in pilots/briefs/[!_]*.md; do
  head -1 "$f" | grep -qE '^(The commission: |There is no commission)' || say "$f must start with 'The commission: '"
  bad=$(grep -oE '<<[a-z-]+>>' "$f" | sort -u | grep -vE '^<<(about-me|questions|project|name)>>$')
  [ -n "$bad" ] && say "$f uses an unknown token: $bad"
done

# 4. The runner must not hand the model bare Glob or Grep: unscoped, they can search the whole disk.
if grep -nE '"--allowedTools".*"(Glob|Grep)"' pilots/rig/run.py; then
  say "run.py allows Glob or Grep without a folder scope"
fi

if [ $fail = 0 ]; then echo "All checks passed."; fi
exit $fail

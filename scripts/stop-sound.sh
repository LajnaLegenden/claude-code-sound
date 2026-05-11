#!/usr/bin/env bash
cat >/dev/null 2>&1

pidfile="${TMPDIR:-/tmp}/claude-input-sound-$(id -u 2>/dev/null || echo user).pid"

# Always mark a cooldown so play-sound.sh suppresses the next play (e.g. the
# Stop event that fires immediately after Claude's short reply to your input).
: > "${pidfile}.cooldown"

[ -f "$pidfile" ] || exit 0

pid=$(cat "$pidfile" 2>/dev/null)
rm -f "$pidfile"
[ -n "$pid" ] || exit 0

case "$(uname -s)" in
  MINGW*|MSYS*|CYGWIN*|Windows_NT)
    taskkill.exe //F //T //PID "$pid" >/dev/null 2>&1 || true
    ;;
  *)
    kill -- -"$pid" 2>/dev/null || kill "$pid" 2>/dev/null || true
    ;;
esac

exit 0

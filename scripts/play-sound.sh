#!/usr/bin/env bash
cat >/dev/null 2>&1

if [ "${CLAUDE_PLUGIN_OPTION_ENABLED:-true}" = "false" ]; then
  exit 0
fi

pidfile="${TMPDIR:-/tmp}/claude-input-sound-$(id -u 2>/dev/null || echo user).pid"
cooldown_file="${pidfile}.cooldown"
COOLDOWN_SECONDS=3

if [ -f "$cooldown_file" ]; then
  now=$(date +%s 2>/dev/null)
  mtime=$(stat -c %Y "$cooldown_file" 2>/dev/null || stat -f %m "$cooldown_file" 2>/dev/null)
  if [ -n "$now" ] && [ -n "$mtime" ] && [ "$((now - mtime))" -lt "$COOLDOWN_SECONDS" ]; then
    exit 0
  fi
  rm -f "$cooldown_file"
fi

if [ -f "$pidfile" ]; then
  prev=$(cat "$pidfile" 2>/dev/null)
  if [ -n "$prev" ] && kill -0 "$prev" 2>/dev/null; then
    exit 0
  fi
  rm -f "$pidfile"
fi

file="${CLAUDE_PLUGIN_OPTION_CUSTOM_SOUND_FILE:-}"
if [ -z "$file" ]; then
  name="${CLAUDE_PLUGIN_OPTION_SOUND:-bell}"
  file="${CLAUDE_PLUGIN_ROOT}/sounds/${name}.wav"
  [ -f "$file" ] || file="${CLAUDE_PLUGIN_ROOT}/sounds/bell.wav"
fi
[ -f "$file" ] || exit 0

spawn() {
  if command -v setsid >/dev/null 2>&1; then
    setsid "$@" >/dev/null 2>&1 < /dev/null &
  else
    "$@" >/dev/null 2>&1 < /dev/null &
  fi
  echo $! > "$pidfile"
  disown 2>/dev/null || true
}

case "$(uname -s)" in
  Linux*)
    if   command -v paplay   >/dev/null 2>&1; then spawn paplay  "$file"
    elif command -v pw-play  >/dev/null 2>&1; then spawn pw-play "$file"
    elif command -v aplay    >/dev/null 2>&1; then spawn aplay -q "$file"
    elif command -v play     >/dev/null 2>&1; then spawn play  -q "$file"
    fi
    ;;
  Darwin*)
    command -v afplay >/dev/null 2>&1 && spawn afplay "$file"
    ;;
  MINGW*|MSYS*|CYGWIN*|Windows_NT)
    if command -v powershell.exe >/dev/null 2>&1; then
      spawn powershell.exe -NoProfile -Command \
        "(New-Object Media.SoundPlayer '$file').PlaySync()"
    fi
    ;;
esac

exit 0

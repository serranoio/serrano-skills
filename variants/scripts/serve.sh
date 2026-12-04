#!/usr/bin/env bash
# serve.sh <name> start|stop|restart [slot…]
#
# Starts or stops the dev servers of experiment <name> (all variants when no
# slots are given; the base only when named). Servers run detached with
# nohup, so they outlive the tool call that started them; logs go to
# <git-common-dir>/variants/<name>/<slot>.log.
source "$(dirname "$0")/lib.sh"

[ $# -ge 2 ] || die "usage: serve.sh <name> start|stop|restart [slot…]"
name="$1"; action="$2"; shift 2
dir="$(state_dir "$name")"
[ -d "$dir" ] || die "no experiment '$name'"
slots="$*"
[ -n "$slots" ] || slots="$(letters "$dir" | grep -vx base || true)"
dev="$(cat "$dir/dev" 2>/dev/null || true)"

stop_slot() {
  local slot="$1" port pid
  port="$(cat "$dir/$slot.port")"
  pid="$(cat "$dir/$slot.pid" 2>/dev/null || true)"
  [ -n "$pid" ] && kill "$pid" 2>/dev/null || true
  # The dev command's children hold the port; stop whatever listens there.
  lsof -nP -tiTCP:"$port" -sTCP:LISTEN 2>/dev/null | xargs kill 2>/dev/null || true
  rm -f "$dir/$slot.pid"
  say "$slot: stopped (port $port)"
}

start_slot() {
  local slot="$1" port path cmd pid i
  port="$(cat "$dir/$slot.port")"
  path="$(cat "$dir/$slot.path")"
  if http_up "$port"; then say "$slot: already up at http://localhost:$port/"; return; fi
  port_in_use "$port" && die "$slot: port $port is taken by something else"
  [ -n "$dev" ] || die "no dev command; set one with spawn.sh --dev"
  cmd="${dev//\{port\}/$port}"
  # `;` not `&&`: `a && b &` would background the whole list, leaving a
  # subshell waiting on the server and holding the caller's output open.
  (cd "$path" || exit 1; nohup sh -c "exec $cmd" > "$dir/$slot.log" 2>&1 < /dev/null & echo $! > "$dir/$slot.pid")
  for i in $(seq 1 60); do
    http_up "$port" && { say "$slot: up at http://localhost:$port/ ($path)"; return; }
    pid="$(cat "$dir/$slot.pid")"
    kill -0 "$pid" 2>/dev/null || { tail -20 "$dir/$slot.log" >&2; die "$slot: server exited (log: $dir/$slot.log)"; }
    sleep 1
  done
  die "$slot: not up after 60s (log: $dir/$slot.log)"
}

for slot in $slots; do
  [ -f "$dir/$slot.port" ] || die "no slot '$slot' in '$name'"
  case "$action" in
    start) start_slot "$slot" ;;
    stop) stop_slot "$slot" ;;
    restart) stop_slot "$slot"; start_slot "$slot" ;;
    *) die "action must be start, stop or restart" ;;
  esac
done

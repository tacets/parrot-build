# --- HTB/pentest helper: tun0 IP as LHOST ---
# lhost           -> prints current tun0 IPv4 (live, re-reads each call)
# $LHOST          -> captured at shell start; use in payloads / msfconsole
# lhost -c        -> copies the IP to clipboard (needs xclip)
lhost() {
  local ip
  ip=$(ip -4 -o addr show tun0 2>/dev/null | awk '{print $4}' | cut -d/ -f1)
  [ -z "$ip" ] && { echo "tun0 down" >&2; return 1; }
  if [ "$1" = "-c" ]; then
    printf '%s' "$ip" | xclip -selection clipboard 2>/dev/null && echo "copied: $ip" || echo "$ip (xclip not found)"
  else
    echo "$ip"
  fi
}
export LHOST="$(ip -4 -o addr show tun0 2>/dev/null | awk '{print $4}' | cut -d/ -f1)"

# --- Refresh prompt IP (tun0) on every prompt, not just at shell start ---
__refresh_ip() {
  local t
  t=$(ip -4 -o addr show tun0 2>/dev/null | awk '{print $4}' | cut -d/ -f1)
  if [ -n "$t" ]; then
    IP="$t"
  else
    # fall back to the interface holding the default route
    local dev
    dev=$(ip route show default 2>/dev/null | awk '{print $5; exit}')
    IP=$(ip -4 -o addr show "$dev" 2>/dev/null | awk '{print $4}' | cut -d/ -f1)
  fi
}
case "$PROMPT_COMMAND" in
  *__refresh_ip*) ;;                                  # already added
  "") PROMPT_COMMAND="__refresh_ip" ;;
  *)  PROMPT_COMMAND="__refresh_ip; $PROMPT_COMMAND" ;;
esac

bh-wipe() {
  # Restart FIRST. The DETACH DELETE fails on degraded neo4j/postgres connections
  # (even on a tiny graph), so the old delete-then-restart order left the data
  # behind: the restart healed the connection too late, and the wipe looked like
  # it worked. Clear the connection, wait for the app, THEN delete, THEN verify.
  # Keep the MigrationData marker so no re-seed restart is needed.
  local cs="sudo docker exec server-graph-db-1 cypher-shell -u neo4j -p bloodhoundcommunityedition --format plain"
  echo "bh-wipe: restarting app to clear connections..."
  sudo docker restart server-bloodhound-1 >/dev/null
  local i
  for i in $(seq 1 30); do
    [ "$(curl -s -o /dev/null -w '%{http_code}' --max-time 3 http://127.0.0.1:8088/ui/login 2>/dev/null)" = "200" ] && break
    sleep 2
  done
  $cs "MATCH (n) WHERE NOT n:MigrationData DETACH DELETE n;" >/dev/null 2>&1
  local n
  n=$($cs "MATCH (n) WHERE NOT n:MigrationData RETURN count(n);" 2>/dev/null | tail -1 | tr -dc '0-9')
  if [ "${n:-1}" = "0" ]; then
    echo "BloodHound wiped: clean (0 domain/sample nodes; MigrationData marker kept)."
  else
    echo "bh-wipe: WARNING, ${n:-?} nodes still present after delete. Re-run bh-wipe; if it persists the connection is still degraded (check: sudo docker ps)."
  fi
}

. "$HOME/.local/bin/env"
export PATH="$HOME/.local/bin:$PATH"

alias xfreerdp='xfreerdp3'

# rust/go toolchains installed by this role; guarded so a fresh box still opens a shell
[ -s "$HOME/.cargo/env" ] && . "$HOME/.cargo/env"
export PATH="$PATH:$HOME/go/bin"

# sshm: fzf picker over every Host in your ssh config, opened as tmux tabs (a MobaXterm stand-in).
#
#   sshm               pick host(s); Enter opens each as a window in the "ssh" tmux session
#   sshm <query>       same, pre-filtered; connects straight away if only one host matches
#   sshm edit          edit the encrypted server list with sops (rebuild afterwards)
#
# Hosts come from ~/.ssh/config, ~/.ssh/config.d/* and /etc/ssh/ssh_config. Search matches the
# alias, user, HostName (IP or domain) and an optional `#tags:` comment inside a Host block.

session=${SSHM_SESSION:-ssh}
servers_file=${SSHM_SERVERS:-$HOME/.dotfiles/secrets/home/.ssh/config.d/servers}
self=$(realpath "$0")

list_hosts() {
  shopt -s nullglob
  local files=()
  for f in "$HOME"/.ssh/config.d/* "$HOME/.ssh/config" /etc/ssh/ssh_config; do
    [[ -r $f ]] && files+=("$f")
  done
  printf '%-22s %-14s %-32s %-6s %s\n' NAME USER HOST PORT TAGS
  ((${#files[@]})) || return 0
  awk '
    function flush(   i, n, a) {
      if (aliases != "") {
        n = split(aliases, a, /[ \t]+/)
        for (i = 1; i <= n; i++) {
          if (a[i] ~ /[*?!]/ || seen[a[i]]++) continue
          printf "%-22s %-14s %-32s %-6s %s\n", a[i], (user ? user : "-"), (hn ? hn : a[i]), (port ? port : 22), tags
        }
      }
      aliases = user = hn = port = tags = ""
    }
    FNR == 1 { flush() }
    {
      line = $0
      sub(/^[ \t]+/, "", line)
      sub(/[ \t\r]+$/, "", line)
    }
    tolower(line) ~ /^#[ \t]*tags:/ { sub(/^#[ \t]*[^:]*:[ \t]*/, "", line); tags = line; next }
    line == "" || line ~ /^#/ { next }
    {
      key = tolower(line); sub(/[ \t=].*/, "", key)
      val = line; sub(/^[^ \t=]+[ \t]*=?[ \t]*/, "", val)
    }
    key == "host"     { flush(); aliases = val; next }
    key == "match"    { flush(); next }
    key == "hostname" { hn = val }
    key == "user"     { user = val }
    key == "port"     { port = val }
    END { flush() }
  ' "${files[@]}" | sort -k1,1
}

# Runs inside each tmux window: a clean `exit` closes it, a dropped connection offers reconnect.
connect() {
  local host=$1 rc key
  while true; do
    ssh "$host"
    rc=$?
    ((rc == 0)) && exit 0
    printf '\n\033[2m[%s] disconnected (exit %d) - r: reconnect, any other key: close\033[0m' "$host" "$rc"
    read -rsn1 key || exit 0
    [[ $key == r ]] || exit 0
    printf '\n'
  done
}

preview() {
  local host=$1
  printf '\033[1m%s\033[0m\n\n' "$host"
  ssh -G "$host" 2>/dev/null |
    grep -Ei '^(hostname|user|port|identityfile|proxyjump|localforward|remoteforward|dynamicforward) ' |
    sed -E 's/^([a-z]+) /\1\t/' | column -t -s $'\t'
  if tmux has-session -t "=$session" 2>/dev/null &&
    tmux list-windows -t "=$session" -F '#W' | grep -Fxq "$host"; then
    printf '\n\033[32m● open in tmux session "%s"\033[0m\n' "$session"
  fi
}

# Prints the id of a window running `connect <host>`, creating the session/window as needed.
# mode: tab (reuse an existing window for the host) | new (always a fresh window)
open_window() {
  local host=$1 mode=$2 wid=""
  if ! tmux has-session -t "=$session" 2>/dev/null; then
    tmux new-session -d -s "$session" -n "$host" -P -F '#{window_id}' "$self __connect $host"
    return
  fi
  if [[ $mode == tab ]]; then
    wid=$(tmux list-windows -t "=$session" -F '#{window_id} #{window_name}' |
      awk -v h="$host" '$2 == h { print $1; exit }')
  fi
  [[ -n $wid ]] || wid=$(tmux new-window -d -t "=$session:" -n "$host" -P -F '#{window_id}' "$self __connect $host")
  printf '%s\n' "$wid"
}

focus() {
  local wid=$1
  tmux select-window -t "$wid"
  if [[ -n ${TMUX:-} ]]; then
    tmux switch-client -t "=$session"
  else
    exec tmux attach-session -t "=$session"
  fi
}

# action: tab | new | vsplit | hsplit
open_hosts() {
  local action=$1 wid="" host
  shift
  for host in "$@"; do
    case $action in
      vsplit | hsplit)
        if [[ -n ${TMUX:-} ]]; then
          local flag=-h
          [[ $action == hsplit ]] && flag=-v
          tmux split-window "$flag" "$self __connect $host"
          continue
        fi
        wid=$(open_window "$host" tab)
        ;;
      *) wid=$(open_window "$host" "$action") ;;
    esac
  done
  [[ -n $wid ]] && focus "$wid"
  return 0
}

pick() {
  local out key
  local hosts=()
  out=$(list_hosts | fzf --multi --header-lines=1 --layout=reverse --border=rounded \
    --prompt='ssh > ' --query="${1:-}" --select-1 --exit-0 \
    --header=$'enter: tab  ctrl-n: new tab  ctrl-v/ctrl-x: split  ctrl-y: copy cmd  tab: multi-select\n' \
    --expect=ctrl-n,ctrl-v,ctrl-x \
    --bind="ctrl-y:execute-silent(printf 'ssh %s' {1} | wl-copy)+abort" \
    --preview="$self __preview {1}" --preview-window='right,45%,border-left') || return 0

  key=$(head -n1 <<<"$out")
  mapfile -t hosts < <(tail -n +2 <<<"$out" | awk '{ print $1 }')
  ((${#hosts[@]})) || return 0
  case $key in
    ctrl-n) open_hosts new "${hosts[@]}" ;;
    ctrl-v) open_hosts vsplit "${hosts[@]}" ;;
    ctrl-x) open_hosts hsplit "${hosts[@]}" ;;
    *) open_hosts tab "${hosts[@]}" ;;
  esac
}

case ${1:-} in
  __connect) connect "$2" ;;
  __preview) preview "$2" ;;
  list) list_hosts ;;
  edit)
    [[ -e $servers_file ]] || {
      echo "No $servers_file yet. Create it with: add-secret <file> home/.ssh/config.d/servers" >&2
      exit 1
    }
    sops edit --input-type binary --output-type binary "$servers_file"
    echo "Saved. Rebuild (snr) to decrypt the new list into ~/.ssh/config.d/servers."
    ;;
  -h | --help) sed -n '2,9p' "$self" | sed 's/^# \{0,1\}//' ;;
  *) pick "${1:-}" ;;
esac

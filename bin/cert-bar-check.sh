#!/usr/bin/env sh
set -eu
trap 'exit 0' PIPE
cfg="${1:-targets.toml}"
awk -F'"' '/^host[[:space:]]*=/{print $2}' "$cfg" | while IFS= read -r host; do
  end=$(openssl s_client -servername "$host" -connect "$host:443" </dev/null 2>/dev/null | openssl x509 -noout -enddate | cut -d= -f2)
  days=$(( ($(date -u -d "$end" +%s) - $(date -u +%s)) / 86400 ))
  printf "%-24s %3dd %s\n" "$host" "$days" "$(awk -v n="$days" 'BEGIN{for(i=0;i<n/10&&i<30;i++)printf "#"}')"
done
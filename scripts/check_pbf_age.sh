#!/usr/bin/env bash
set -euo pipefail

# Usage: check_pbf_age.sh <pbf_file> [max_age_days]
# Exit status: 0 => file missing or too old (download required)
#              1 => file is recent enough (keep)

pbf_file=${1:-}
max_age_days=${2:-30}

if [[ -z "$pbf_file" ]]; then
  echo "Usage: $0 <pbf_file> [max_age_days]" >&2
  exit 1
fi

if [[ ! -f "$pbf_file" ]]; then
  exit 0
fi

if ! [[ "$max_age_days" =~ ^[0-9]+$ ]]; then
  echo "Invalid max_age_days: $max_age_days" >&2
  exit 1
fi

mnow=$(date +%s)
if mtime=$(stat -c %Y "$pbf_file" 2>/dev/null); then
  :
elif mtime=$(stat -f %m "$pbf_file" 2>/dev/null); then
  :
else
  echo "Unable to determine modification time for $pbf_file" >&2
  exit 1
fi
max_age_seconds=$((max_age_days * 24 * 60 * 60))
age=$((mnow - mtime))

if (( age > max_age_seconds )); then
  echo "$(basename "$pbf_file") is older than $max_age_days days ($((age / 86400)) days); refreshing."
  exit 0
fi

exit 1

#!/usr/bin/env bash
# ctx.sh — context occupancy estimate against the smart/dumb threshold.
#
# Numeric mode checks the conservative checkpoint threshold. Estimate mode
# measures supplied text only; it cannot inspect a host's active context.
#
# Usage:   ctx.sh <used_tokens> [window_tokens]
#          ctx.sh --estimate [--scope partial|transcript|active] [--window N] < text
# Prints:  "<N>%"  (integer percent of window used)
# Exit:    0 if under threshold (smart), 2 if at/over threshold (checkpoint now)
# Env:     HARNESS_CTX_THRESHOLD  (default 40)  — the smart/dumb line in percent
#          HARNESS_CTX_WINDOW     (default 200000) — fallback window if arg omitted
set -u

usage() {
  cat <<'EOF'
ctx.sh — context occupancy vs the smart/dumb threshold (default 40%).

usage: ctx.sh <used_tokens> [window_tokens]
prints: "<N>%"   exit: 0 if under threshold (smart), 2 if at/over (checkpoint now)

       ctx.sh --estimate [--scope partial|transcript|active] [--window N] < text
prints: tokens_est=<N> source=bytes/4 scope=<scope> ctx_est_pct=<N|unknown>
Estimates ceil(UTF-8 bytes/4); default scope is partial. A percentage requires
active scope and an explicit window (--window or HARNESS_CTX_WINDOW).
Estimates are advisory: exit 0 on success, 64 for invalid arguments.

env:
  HARNESS_CTX_THRESHOLD   smart/dumb line in percent (default 40)
  HARNESS_CTX_WINDOW      window if 2nd arg omitted (default 200000)

examples:
  ctx.sh 50000 200000                      # 25%  -> exit 0 (smart)
  ctx.sh 80000 200000                      # 40%  -> exit 2 (checkpoint)
  HARNESS_CTX_THRESHOLD=30 ctx.sh 60000    # 30%  -> exit 2 (stricter line)
  HARNESS_CTX_THRESHOLD=60 ctx.sh 120000   # 60%  -> exit 0 (looser line)
  printf abcde | ctx.sh --estimate        # tokens_est=2, occupancy unknown

See ~/.harness-mini/docs/smart-dumb.md for when to move the line.
EOF
}

estimate_text() {
  local scope=partial window="${HARNESS_CTX_WINDOW:-}" bytes tokens pct=unknown
  while [ "$#" -gt 0 ]; do
    case "$1" in
      --scope|--window)
        if [ "$#" -lt 2 ] || [ -z "$2" ]; then usage >&2; return 64; fi
        case "$1" in
          --scope) scope="$2" ;;
          --window) window="$2" ;;
        esac
        shift 2 ;;
      *) usage >&2; return 64 ;;
    esac
  done
  case "$scope" in
    partial|transcript|active) ;;
    *) echo 'ctx.sh: scope must be partial, transcript, or active' >&2; return 64 ;;
  esac
  if [ -n "$window" ]; then
    case "$window" in
      *[!0-9]*) echo 'ctx.sh: window must be a positive integer' >&2; return 64 ;;
    esac
    if ! [ "$window" -gt 0 ] 2>/dev/null; then
      echo 'ctx.sh: window must be a positive integer' >&2; return 64
    fi
    window=$((10#$window))
  fi
  # Read stdin directly so trailing newlines are counted too.
  bytes=$(LC_ALL=C wc -c) || return 1
  tokens=$(( (bytes + 3) / 4 ))
  if [ "$scope" = active ] && [ -n "$window" ]; then
    pct=$(( tokens * 100 / window ))
  fi
  printf 'tokens_est=%s source=bytes/4 scope=%s ctx_est_pct=%s\n' "$tokens" "$scope" "$pct"
}

case "${1:-}" in
  -h|--help) usage; exit 0 ;;
  --estimate) shift; estimate_text "$@"; exit $? ;;
esac

used="${1:-}"
window="${2:-${HARNESS_CTX_WINDOW:-200000}}"
threshold="${HARNESS_CTX_THRESHOLD:-40}"

if [ -z "$used" ]; then
  usage >&2
  exit 64
fi
if ! [ "$used" -ge 0 ] 2>/dev/null || ! [ "$window" -gt 0 ] 2>/dev/null; then
  echo "ctx.sh: used and window must be positive integers" >&2
  exit 64
fi

pct=$(( used * 100 / window ))
echo "${pct}%"

if [ "$pct" -ge "$threshold" ]; then
  exit 2
fi
exit 0

#!/usr/bin/env bash
# Quick report from an Nginx or Apache access log (combined format):
# requests, status codes, top IPs, top URLs, 5xx errors, bots and suspicious paths.
# Usage: ./access-log-report.sh /var/log/nginx/access.log [top-N]
#        zcat access.log.2.gz | ./access-log-report.sh - 20
set -u

LOG="${1:--}"
TOP="${2:-10}"
TMP=$(mktemp); trap 'rm -f "$TMP"' EXIT

if [ "$LOG" = "-" ]; then cat > "$TMP"; else cat "$LOG" > "$TMP"; fi
[ -s "$TMP" ] || { echo "Empty log"; exit 1; }

hdr() { printf '\n\e[1m%s\e[0m\n' "$*"; }

total=$(wc -l < "$TMP")
first=$(head -n1 "$TMP" | awk -F'[][]' '{print $2}')
last=$(tail -n1 "$TMP" | awk -F'[][]' '{print $2}')
echo "Requests: $total   From: $first   To: $last"

hdr "Status codes"
awk '{print $9}' "$TMP" | grep -E '^[0-9]{3}$' | sort | uniq -c | sort -rn | \
  awk -v t="$total" '{printf "  %-4s %8d  %5.1f%%\n", $2, $1, $1*100/t}'

hdr "Top $TOP client IPs"
awk '{print $1}' "$TMP" | sort | uniq -c | sort -rn | head -n "$TOP" | awk '{printf "  %8d  %s\n", $1, $2}'

hdr "Top $TOP URLs (without query string)"
awk '{split($7,a,"?"); print a[1]}' "$TMP" | sort | uniq -c | sort -rn | head -n "$TOP" | awk '{printf "  %8d  %s\n", $1, $2}'

hdr "Top $TOP URLs returning 5xx"
awk '$9 ~ /^5/ {split($7,a,"?"); print $9, a[1]}' "$TMP" | sort | uniq -c | sort -rn | head -n "$TOP" | \
  awk '{printf "  %8d  %s %s\n", $1, $2, $3}'

hdr "Requests per hour"
awk -F: '{print $2":00"}' "$TMP" | sort | uniq -c | awk '{printf "  %s  %8d\n", $2, $1}'

hdr "Top $TOP user agents"
awk -F'"' '{print $6}' "$TMP" | sort | uniq -c | sort -rn | head -n "$TOP" | \
  awk '{c=$1; $1=""; printf "  %8d %s\n", c, substr($0,1,100)}'

hdr "Probes for common attack paths"
grep -Ec '(wp-login\.php|xmlrpc\.php|\.env|\.git/|phpmyadmin|/vendor/phpunit|wp-config\.php)' "$TMP" | \
  awk '{print "  " $1 " requests to wp-login, xmlrpc, .env, .git, phpMyAdmin and similar"}'
grep -E '(wp-login\.php|xmlrpc\.php|\.env|\.git/|phpmyadmin)' "$TMP" | awk '{print $1}' | sort | uniq -c | sort -rn | head -n 5 | \
  awk '{printf "  %8d  %s\n", $1, $2}'

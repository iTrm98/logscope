#!/usr/bin/env bash
# gen_log.sh LINES - print LINES random combined-log-format lines (seeded, reproducible)
awk -v n="${1:?usage: gen_log.sh LINES}" 'BEGIN {
  srand(42)
  split("/ /index.html /login /api/data /about /contact /wp-login.php /admin /style.css /app.js", p, " ")
  split("200 200 200 200 200 200 304 301 404 404 401 403 500 502", s, " ")
  for (i = 1; i <= n; i++) {
    ip = sprintf("10.%d.%d.%d", int(rand() * 4), int(rand() * 50), int(rand() * 250))
    printf "%s - - [14/Dec/2026:10:%02d:%02d +0300] \"GET %s HTTP/1.1\" %s %d \"-\" \"Mozilla/5.0 (X11; Linux x86_64)\"\n",
      ip, int(rand() * 60), int(rand() * 60), p[int(rand() * 10) + 1], s[int(rand() * 14) + 1], int(rand() * 50000)
  }
}'

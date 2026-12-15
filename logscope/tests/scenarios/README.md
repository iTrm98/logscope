# Scenario logs

Small mock access logs, each telling one story, for demonstrating logscope.
All IP addresses are from the documentation ranges (RFC 5737), so none are real.

| File | Story | Run | What to point at |
|---|---|---|---|
| `attack.log` | A bot tries to break in | `logscope -n 3 attack.log` | One IP (203.0.113.66) sends 45 of 60 requests; 4xx is 75%; `/wp-login.php` tops the paths |
| | | `logscope -s 401 attack.log` | All 33 failed logins come from that one IP |
| `outage.log` | The server fails for a few minutes | `logscope -n 3 outage.log` | 5xx jumps to 40%; 502 and 503 appear in the top status codes; `/api/cart` is the top path |
| `broken-link.log` | A deleted page is still linked from a blog post | `logscope -s 404 broken-link.log` | 13 of the 17 not-found errors are one file: `/docs/install-guide.pdf` |

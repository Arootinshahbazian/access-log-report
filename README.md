# access-log-report

**What is hitting my site?** One script that turns an Nginx or Apache access log (combined format) into a readable report, using only `awk`, `sort` and `uniq`:

- Total requests and time range
- Status codes with percentages
- Top client IPs and top URLs
- URLs returning **5xx** errors
- Requests per hour (find the spike)
- Top user agents (bots and crawlers)
- Probes for `wp-login.php`, `xmlrpc.php`, `.env`, `.git/`, phpMyAdmin and the IPs behind them

## Use

```bash
chmod +x access-log-report.sh
./access-log-report.sh /var/log/nginx/access.log
./access-log-report.sh /var/log/apache2/access.log 20       # top 20
zcat /var/log/nginx/access.log.2.gz | ./access-log-report.sh -
```

## When you find something

- A single IP flooding the site → [Nginx Rate Limiting with limit_req](https://arootinshahbazi.com/en/nginx-rate-limiting-limit-req-login-api/)
- Many `wp-login.php` hits → [Protecting wp-admin with Basic Auth](https://arootinshahbazi.com/en/wp-admin-basic-auth-htpasswd-en/)
- 502 / 504 errors → [nginx-php-fpm-configs](https://github.com/Arootinshahbazian/nginx-php-fpm-configs)

## Related articles

- [Analyzing Access Logs with awk](https://arootinshahbazi.com/en/awk-access-log-analysis-en/)
- [Searching Server Logs Fast with grep](https://arootinshahbazi.com/en/grep-search-server-logs-en/)
- [rsyslog on Linux: Shipping Logs to a Central Server](https://arootinshahbazi.com/en/rsyslog-remote-logging-linux-en/)

## License

MIT. Site under attack or suddenly slow? [arootinshahbazi.com/en/services](https://arootinshahbazi.com/en/services/)

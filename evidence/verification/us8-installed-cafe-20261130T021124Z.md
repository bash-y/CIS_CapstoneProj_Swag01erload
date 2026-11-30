# Installed café traffic checks

Test started 2026-11-30 02:11:24 UTC. The installed Docker firewall reported defended mode. No rules or service settings were changed.

| Source | Destination | Expected | Observed |
| --- | --- | --- | --- |
| Guest 192.168.10.50 | WAF 192.168.20.15:8080, GET /login.php?run=cafe-accept-1796004684 | Login page available | HTTP 200. One WAF container log line contained the unique request marker. |
| Same Guest | Staff portal 192.168.20.20:80 | Denied | curl timed out after three seconds, exit 28. Guest-to-Business router LOG and DROP packet counters both rose from 12 to 15. |
| Employee workstation | Same staff portal | Available | HTTP/1.0 200 OK. |

Counters were sampled using `iptables -nvx -L FORWARD` inside the router before and after the three requests. The specific TCP allow rule for the WAF rose from zero to six packets. WAF logging was checked through container stdout by searching for the marker, without publishing request headers or cookies. The marker came from an ordinary curl request. Scanner attribution, WAN behavior and native pfSense were outside this run.

\# rsyslog



\## Overview



...



\## Installation



...



\## Configuration



...



\## Validation



...



\## Troubleshooting



...



\## Lessons Learned



\- Always validate the configuration before restarting:



```bash

rsyslogd -N1

```



\- Confirm UDP/TCP port 514 is listening.



\- Use `tcpdump` before assuming rsyslog is broken.



\- Check Azure Monitor Agent and the Data Collection Rule if logs are not reaching Microsoft Sentinel.


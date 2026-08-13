\# Linux System Services



\## Overview



This document contains the most common Linux service management commands used to monitor, start, stop, restart, and troubleshoot services on Red Hat Enterprise Linux.



These commands were frequently used while configuring rsyslog, Azure Arc, Azure Monitor Agent, and other services within the cybersecurity lab.



\---



\# Check Service Status



View the current status of a service.



```bash

systemctl status rsyslog

```



Example:



```bash

systemctl status sshd

```



\---



\# Start a Service



```bash

sudo systemctl start rsyslog

```



\---



\# Stop a Service



```bash

sudo systemctl stop rsyslog

```



\---



\# Restart a Service



```bash

sudo systemctl restart rsyslog

```



Restart SSH.



```bash

sudo systemctl restart sshd

```



\---



\# Reload a Service



Reload configuration without fully restarting.



```bash

sudo systemctl reload rsyslog

```



\---



\# Enable a Service



Start automatically during boot.



```bash

sudo systemctl enable rsyslog

```



\---



\# Disable a Service



Prevent automatic startup.



```bash

sudo systemctl disable rsyslog

```



\---



\# Check if a Service is Enabled



```bash

systemctl is-enabled rsyslog

```



\---



\# Check if a Service is Running



```bash

systemctl is-active rsyslog

```



\---



\# View All Running Services



```bash

systemctl list-units --type=service

```



\---



\# View Failed Services



```bash

systemctl --failed

```



\---



\# View Service Logs



Display logs for a service.



```bash

journalctl -u rsyslog

```



Display the last 100 entries.



```bash

journalctl -u rsyslog -n 100

```



Follow logs in real time.



```bash

journalctl -u rsyslog -f

```



\---



\# View System Logs



Display all system logs.



```bash

journalctl

```



View today's logs.



```bash

journalctl --since today

```



View logs from the last hour.



```bash

journalctl --since "1 hour ago"

```



\---



\# Running Processes



Show running processes.



```bash

ps -ef

```



Search for a process.



```bash

ps -ef | grep rsyslog

```



\---



\# Interactive Process Viewer



```bash

top

```



If installed:



```bash

htop

```



Exit by pressing:



```

q

```



\---



\# Kill a Process



Kill by PID.



```bash

kill PID

```



Force kill.



```bash

kill -9 PID

```



\---



\# Locate a Process ID



```bash

pgrep rsyslog

```



\---



\# Check Memory Usage



```bash

free -h

```



\---



\# Check CPU Information



```bash

lscpu

```



\---



\# Check Uptime



```bash

uptime

```



\---



\# Validation



Check rsyslog.



```bash

systemctl status rsyslog

```



Restart rsyslog.



```bash

sudo systemctl restart rsyslog

```



Confirm it is running.



```bash

systemctl is-active rsyslog

```



View recent logs.



```bash

journalctl -u rsyslog -n 20

```



Check running process.



```bash

ps -ef | grep rsyslog

```



\---



\# Troubleshooting



\## Service will not start



```bash

journalctl -u rsyslog

```



Review the error messages before making changes.



\---



\## Service configuration error



Validate the configuration before restarting.



```bash

sudo rsyslogd -N1

```



\---



\## Service keeps stopping



Check system logs.



```bash

journalctl -xe

```



Check available disk space.



```bash

df -h

```



\---



\# Notes



The `systemctl` and `journalctl` commands are among the most important tools for Linux administration. They are used daily to manage services, investigate failures, and troubleshoot applications running on enterprise Linux servers.


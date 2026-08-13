#!/bin/bash

# ============================================================
# Linux Service Health Check
# ============================================================
#
# Purpose:
# Performs a basic health check of a Linux server.
#
# Checks:
# - Failed systemd services
# - Running services
# - System uptime
# - Disk usage
# - Memory usage
# - CPU/load information
# - Recent system errors
#
# Intended for defensive administration and troubleshooting.
# ============================================================

echo "========================================"
echo " Linux Service Health Check"
echo "========================================"
echo

# ------------------------------------------------------------
# System Information
# ------------------------------------------------------------

echo "---- System Information ----"

echo "Hostname:"
hostname

echo
echo "Kernel:"
uname -r

echo
echo "Current User:"
whoami

echo
echo "Date:"
date

echo

# ------------------------------------------------------------
# Uptime
# ------------------------------------------------------------

echo "---- System Uptime ----"

uptime

echo

# ------------------------------------------------------------
# Failed Services
# ------------------------------------------------------------

echo "---- Failed Services ----"

FAILED_SERVICES=$(systemctl --failed --no-legend 2>/dev/null)

if [ -n "$FAILED_SERVICES" ]; then

    echo "$FAILED_SERVICES"

else

    echo "No failed systemd services detected."

fi

echo

# ------------------------------------------------------------
# Running Services
# ------------------------------------------------------------

echo "---- Running Services ----"

systemctl \
    list-units \
    --type=service \
    --state=running \
    --no-pager \
    --no-legend 2>/dev/null |
head -30

echo

# ------------------------------------------------------------
# Important Services
# ------------------------------------------------------------

echo "---- Important Service Status ----"

SERVICES=(
    "rsyslog"
    "sshd"
    "firewalld"
)

for SERVICE in "${SERVICES[@]}"; do

    if systemctl list-unit-files \
        2>/dev/null |
        grep -q "^${SERVICE}.service"; then

        if systemctl is-active --quiet "$SERVICE"; then

            echo "$SERVICE: RUNNING"

        else

            echo "$SERVICE: NOT RUNNING"

        fi

    else

        echo "$SERVICE: not installed or not available"

    fi

done

echo

# ------------------------------------------------------------
# Disk Usage
# ------------------------------------------------------------

echo "---- Disk Usage ----"

df -h

echo

# ------------------------------------------------------------
# High Disk Utilisation
# ------------------------------------------------------------

echo "---- Disk Usage Warnings ----"

DISK_WARNING=0

while read -r filesystem size used avail use mountpoint; do

    USAGE=$(echo "$use" | tr -d '%')

    if [[ "$USAGE" =~ ^[0-9]+$ ]] && [ "$USAGE" -ge 80 ]; then

        echo "WARNING: $mountpoint is ${USAGE}% full"
        DISK_WARNING=1

    fi

done < <(df -P -x tmpfs -x devtmpfs | tail -n +2)

if [ "$DISK_WARNING" -eq 0 ]; then

    echo "No filesystems above 80% utilisation."

fi

echo

# ------------------------------------------------------------
# Memory Usage
# ------------------------------------------------------------

echo "---- Memory Usage ----"

free -h

echo

# ------------------------------------------------------------
# Load Average
# ------------------------------------------------------------

echo "---- CPU / Load ----"

if [ -f /proc/loadavg ]; then

    echo "Load average:"
    cat /proc/loadavg

fi

echo
echo "CPU summary:"

if command -v lscpu >/dev/null 2>&1; then

    lscpu |
    grep -E \
        'Model name|CPU\(s\)|Thread|Core|Socket' |
    head -10

else

    echo "lscpu is unavailable"

fi

echo

# ------------------------------------------------------------
# Top Processes
# ------------------------------------------------------------

echo "---- Top CPU Processes ----"

ps \
    -eo pid,user,comm,%cpu,%mem \
    --sort=-%cpu |
head -11

echo

echo "---- Top Memory Processes ----"

ps \
    -eo pid,user,comm,%cpu,%mem \
    --sort=-%mem |
head -11

echo

# ------------------------------------------------------------
# Recent System Errors
# ------------------------------------------------------------

echo "---- Recent System Errors ----"

journalctl \
    -p err \
    --since "1 hour ago" \
    --no-pager \
    -n 30 2>/dev/null

echo

# ------------------------------------------------------------
# Recent Warnings
# ------------------------------------------------------------

echo "---- Recent System Warnings ----"

journalctl \
    -p warning \
    --since "1 hour ago" \
    --no-pager \
    -n 30 2>/dev/null

echo

# ------------------------------------------------------------
# Failed Login Information
# ------------------------------------------------------------

echo "---- Recent Failed Login Information ----"

if command -v lastb >/dev/null 2>&1; then

    sudo lastb -n 10 2>/dev/null

else

    echo "lastb is not available"

fi

echo

# ------------------------------------------------------------
# Listening Ports
# ------------------------------------------------------------

echo "---- Listening Ports ----"

ss -tulpn 2>/dev/null

echo

# ------------------------------------------------------------
# Health Summary
# ------------------------------------------------------------

echo "---- Health Summary ----"

ISSUES=0

if [ -n "$FAILED_SERVICES" ]; then

    echo "- Failed systemd services detected"
    ((ISSUES++))

fi

if [ "$DISK_WARNING" -eq 1 ]; then

    echo "- One or more filesystems are above 80% utilisation"
    ((ISSUES++))

fi

if ! systemctl is-active --quiet rsyslog 2>/dev/null; then

    if systemctl list-unit-files \
        2>/dev/null |
        grep -q '^rsyslog.service'; then

        echo "- rsyslog is not running"
        ((ISSUES++))

    fi

fi

if [ "$ISSUES" -eq 0 ]; then

    echo "No obvious high-level system health issues detected."

else

    echo
    echo "$ISSUES potential issue(s) identified."

fi

echo
echo "Linux service health check completed."
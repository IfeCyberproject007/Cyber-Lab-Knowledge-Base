\# Linux Package Management – RHEL



\## Overview



Package management is used to install, update, remove, and maintain software on Linux systems.



In the lab, package management is particularly important on the RHEL server used for:



```text

Syslog collection

rsyslog

Azure Arc

Azure Monitor Agent

Microsoft Sentinel integration

Network troubleshooting

```



RHEL primarily uses:



```text

DNF

RPM

```



\---



\# DNF



DNF is the primary package-management tool used by modern versions of Red Hat Enterprise Linux.



It can:



```text

Install packages

Remove packages

Update software

Search repositories

Resolve dependencies

View package information

Manage repositories

Apply security updates

```



\---



\# Check DNF Version



```bash

dnf --version

```



\---



\# Search for a Package



```bash

dnf search <PACKAGE>

```



Example:



```bash

dnf search tcpdump

```



\---



\# View Package Information



```bash

dnf info <PACKAGE>

```



Example:



```bash

dnf info rsyslog

```



This can show information including:



```text

Name

Version

Release

Architecture

Repository

Description

```



\---



\# Install a Package



```bash

sudo dnf install <PACKAGE>

```



Example:



```bash

sudo dnf install tcpdump

```



Confirm automatically:



```bash

sudo dnf install -y tcpdump

```



Use `-y` carefully because it automatically accepts prompts.



\---



\# Install Multiple Packages



```bash

sudo dnf install tcpdump bind-utils vim

```



For example:



```text

tcpdump

```



provides packet capture capabilities.



```text

bind-utils

```



provides tools such as:



```text

dig

host

nslookup

```



\---



\# Check Installed Packages



```bash

dnf list installed

```



Search the installed list:



```bash

dnf list installed | grep rsyslog

```



\---



\# Check Whether a Package Is Installed



Using RPM:



```bash

rpm -q rsyslog

```



Example result:



```text

rsyslog-<VERSION>

```



If the package is not installed, RPM reports that it is not installed.



\---



\# List Available Updates



```bash

sudo dnf check-update

```



This checks repositories for available package updates.



Note that `dnf check-update` can return a non-zero exit code when updates are available; this does not necessarily mean the command failed.



\---



\# Update a Package



```bash

sudo dnf upgrade <PACKAGE>

```



Example:



```bash

sudo dnf upgrade rsyslog

```



\---



\# Update the System



```bash

sudo dnf upgrade

```



or:



```bash

sudo dnf update

```



On current DNF-based systems, these are commonly used to update installed packages.



Review changes before applying them to important systems.



\---



\# Security Updates



Security-related advisories can be reviewed using DNF.



Example:



```bash

sudo dnf updateinfo list security

```



Display security advisory information:



```bash

sudo dnf updateinfo info security

```



\---



\# Apply Security Updates



```bash

sudo dnf upgrade --security

```



This can be useful when prioritising security-related package updates.



Always follow the patching and change-management requirements of the environment.



\---



\# Update Information



Display available advisory information:



```bash

dnf updateinfo

```



This may include:



```text

Security advisories

Bug fixes

Enhancements

```



\---



\# CVE Investigation



When investigating a vulnerability, package and advisory information can help determine whether the system is affected.



Useful commands include:



```bash

rpm -q <PACKAGE>

```



```bash

dnf info <PACKAGE>

```



```bash

dnf updateinfo

```



Conceptually:



```text

CVE Identified

&#x20;    ↓

Affected Package?

&#x20;    ↓

Installed Version?

&#x20;    ↓

Fixed Version Available?

&#x20;    ↓

Patch

&#x20;    ↓

Validate

```



\---



\# Remove a Package



```bash

sudo dnf remove <PACKAGE>

```



Example:



```bash

sudo dnf remove <PACKAGE-NAME>

```



Review the dependency list before confirming because other packages may also be removed.



\---



\# DNF History



DNF records package-management transactions.



Display history:



```bash

dnf history

```



This can show:



```text

Transaction ID

Command

Date

Action

Packages altered

```



\---



\# Inspect a Transaction



```bash

dnf history info <ID>

```



Example:



```bash

dnf history info 15

```



This is useful when troubleshooting a problem that began after a package change.



\---



\# Undo a Transaction



DNF may support:



```bash

sudo dnf history undo <ID>

```



However, rollback is not guaranteed to be safe or possible for every transaction.



Dependencies, repository availability, and system state must be considered.



\---



\# RPM



RPM stands for:



```text

RPM Package Manager

```



It provides lower-level package-management capabilities.



DNF generally handles dependency resolution more conveniently, while RPM is useful for querying and inspecting installed packages.



\---



\# Query an Installed RPM



```bash

rpm -q <PACKAGE>

```



Example:



```bash

rpm -q rsyslog

```



\---



\# Display RPM Information



```bash

rpm -qi rsyslog

```



This can display:



```text

Version

Release

Architecture

Install Date

Vendor

Description

```



\---



\# List Files Installed by a Package



```bash

rpm -ql rsyslog

```



This is useful for identifying:



```text

Configuration files

Executables

Documentation

Service files

```



\---



\# Find Which Package Owns a File



```bash

rpm -qf <FILE>

```



Example:



```bash

rpm -qf /usr/sbin/rsyslogd

```



This helps identify which package installed a particular file.



\---



\# Verify an RPM Package



```bash

rpm -V <PACKAGE>

```



Example:



```bash

rpm -V rsyslog

```



RPM compares installed package files against package metadata.



Differences require interpretation because configuration files may legitimately change.



\---



\# Repositories



DNF obtains packages from configured repositories.



Display repositories:



```bash

dnf repolist

```



Display more information:



```bash

dnf repolist -v

```



\---



\# Repository Files



Repository configuration is commonly stored under:



```text

/etc/yum.repos.d/

```



List:



```bash

ls -l /etc/yum.repos.d/

```



Repository configuration should only be changed when the source is trusted and understood.



\---



\# Package Metadata Cache



DNF maintains cached repository metadata.



Clean metadata:



```bash

sudo dnf clean all

```



Rebuild cache:



```bash

sudo dnf makecache

```



This can help when repository metadata becomes stale or inconsistent.



\---



\# Troubleshooting Repository Problems



If package installation fails, check:



```text

Internet connectivity

DNS resolution

Repository configuration

RHEL subscription status

Proxy configuration

Certificates

System time

Firewall rules

```



Test connectivity:



```bash

ping 8.8.8.8

```



Test DNS:



```bash

nslookup redhat.com

```



\---



\# RHEL Subscription Status



RHEL systems may use Red Hat Subscription Management.



Check:



```bash

sudo subscription-manager status

```



List enabled repositories:



```bash

sudo subscription-manager repos --list-enabled

```



The exact output depends on how the RHEL system is registered and licensed.



\---



\# Package Dependencies



Software packages often depend on other packages.



Conceptually:



```text

Application

&#x20;   ↓

Library A

&#x20;   ↓

Library B

```



DNF automatically resolves many dependencies during installation.



This is one reason DNF is generally preferred over manually installing individual RPM files.



\---



\# Installed Package Version



Check:



```bash

rpm -q <PACKAGE>

```



or:



```bash

dnf info installed <PACKAGE>

```



This is particularly useful during vulnerability investigations.



\---



\# Check Kernel Version



```bash

uname -r

```



Installed kernel packages:



```bash

rpm -q kernel

```



Kernel updates may require a reboot before the new kernel becomes active.



\---



\# Check Whether Reboot May Be Required



If the appropriate utility is available:



```bash

dnf needs-restarting -r

```



On some RHEL installations, this functionality may require an additional package/plugin.



A reboot decision should be based on the packages changed and the environment's operational requirements.



\---



\# Verify After Updating



After updating a service package, verify the associated service.



Example:



```bash

systemctl status rsyslog

```



Then test functionality.



For the Syslog collector:



```bash

sudo ss -lunp | grep 514

```



and:



```bash

sudo tcpdump -ni ens192 port 514

```



This confirms that patching has not unexpectedly affected the logging service.



\---



\# Package Management and Services



Installing a package does not always mean its service is automatically:



```text

Enabled

Started

Configured

```



After installation, check:



```bash

systemctl status <SERVICE>

```



Enable where appropriate:



```bash

sudo systemctl enable <SERVICE>

```



Start:



```bash

sudo systemctl start <SERVICE>

```



\---



\# Example – Installing tcpdump



```bash

sudo dnf install tcpdump

```



Verify:



```bash

tcpdump --version

```



Then:



```bash

sudo tcpdump -ni ens192

```



\---



\# Example – Installing DNS Tools



```bash

sudo dnf install bind-utils

```



Then test:



```bash

dig microsoft.com

```



or:



```bash

nslookup microsoft.com

```



\---



\# Example – rsyslog



Check installation:



```bash

rpm -q rsyslog

```



Check service:



```bash

systemctl status rsyslog

```



Check version:



```bash

rsyslogd -v

```



\---



\# Security Considerations



Only install packages from trusted sources.



Avoid:



```text

Unknown repositories

Unverified RPM files

Untrusted installation scripts

Unnecessary software

```



Every additional package can increase:



```text

Attack surface

Maintenance requirements

Patch requirements

Dependency complexity

```



\---



\# Package Management and Vulnerability Management



Package inventory is important during vulnerability remediation.



A typical workflow:



```text

Vulnerability Detected

&#x20;       ↓

Identify Package

&#x20;       ↓

Check Installed Version

&#x20;       ↓

Review Security Advisory

&#x20;       ↓

Update Package

&#x20;       ↓

Restart Service / Reboot if Required

&#x20;       ↓

Validate Functionality

&#x20;       ↓

Rescan / Verify Remediation

```



\---



\# Before Applying Updates



For important systems:



```text

Review available updates

Understand affected services

Check dependencies

Consider backup/snapshot

Plan maintenance window

Understand rollback options

```



For virtual lab servers, a VM snapshot may be useful before significant changes, provided it is managed appropriately and not treated as a permanent backup.



\---



\# After Applying Updates



Validate:



```text

System boots correctly

Network connectivity works

Required services running

Security agents healthy

Logging functioning

Applications accessible

No unexpected errors

```



For the lab Syslog server:



```text

pfSense

&#x20;  ↓

RHEL rsyslog

&#x20;  ↓

Azure Monitor Agent

&#x20;  ↓

Log Analytics

&#x20;  ↓

Microsoft Sentinel

```



The entire telemetry path should still function after relevant system changes.



\---



\# Useful Commands



```bash

dnf search <PACKAGE>

dnf info <PACKAGE>

dnf list installed

dnf check-update

sudo dnf install <PACKAGE>

sudo dnf upgrade

sudo dnf remove <PACKAGE>

dnf updateinfo

dnf history

dnf repolist

rpm -q <PACKAGE>

rpm -qi <PACKAGE>

rpm -ql <PACKAGE>

rpm -qf <FILE>

rpm -V <PACKAGE>

```



\---



\# Troubleshooting Checklist



```text

\[ ] Network connectivity available

\[ ] DNS resolution working

\[ ] Repository enabled

\[ ] Subscription status checked

\[ ] Package name correct

\[ ] Dependencies resolved

\[ ] Disk space available

\[ ] Package installed successfully

\[ ] Service checked

\[ ] Logs reviewed

\[ ] Functionality tested

```



\---



\# Security Checklist



```text

\[ ] Packages installed only when required

\[ ] Trusted repositories used

\[ ] Security advisories reviewed

\[ ] Security updates applied appropriately

\[ ] Installed versions verified

\[ ] Unnecessary packages removed

\[ ] Services validated after patching

\[ ] Vulnerability remediation verified

\[ ] Changes documented

```



\---



\# Lessons Learned



\- DNF is the primary package-management tool for modern RHEL systems.

\- RPM is useful for querying and verifying individual installed packages.

\- Package updates are an important part of vulnerability remediation.

\- `dnf history` can help identify changes that may have caused a problem.

\- Repository and DNS problems can prevent package installation even when DNF itself is functioning correctly.

\- Installing a package does not guarantee that its associated service is configured or running.

\- Security updates should be followed by service and application validation.

\- Kernel and certain library updates may require service restarts or a system reboot.

\- Package management should be treated as part of system security and change management rather than simply software installation.


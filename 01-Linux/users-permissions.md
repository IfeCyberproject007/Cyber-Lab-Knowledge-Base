\# Linux Users and Permissions



\## Overview



Linux uses users, groups, file ownership, and permissions to control access to system resources.



Understanding these controls is important for:



\- System administration

\- Server hardening

\- Least privilege

\- Service configuration

\- Log management

\- Security investigations

\- Troubleshooting access problems



In the lab, these concepts are particularly relevant to the RHEL server used for Syslog collection, Azure Arc, Azure Monitor Agent, and Microsoft Sentinel integration.



\---



\# Current User



Display the currently logged-in user:



```bash

whoami

```



Example:



```text

labadmin

```



\---



\# User Identity



Display information about the current user:



```bash

id

```



Example output:



```text

uid=1000(labadmin) gid=1000(labadmin) groups=1000(labadmin),10(wheel)

```



This shows:



```text

User ID (UID)

Primary Group ID (GID)

Group Membership

```



\---



\# Check Another User



```bash

id <username>

```



Example:



```bash

id labadmin

```



\---



\# List Logged-In Users



```bash

who

```



Another useful command:



```bash

w

```



`w` provides additional information including:



```text

Logged-in users

Login time

Source

Current activity

```



\---



\# User Accounts



Linux user account information is stored in:



```text

/etc/passwd

```



View:



```bash

cat /etc/passwd

```



A typical entry looks similar to:



```text

username:x:1000:1000:User:/home/username:/bin/bash

```



\---



\# /etc/passwd Fields



Conceptually:



```text

Username

&#x20;  :

Password Placeholder

&#x20;  :

UID

&#x20;  :

GID

&#x20;  :

Description

&#x20;  :

Home Directory

&#x20;  :

Login Shell

```



The actual password hash is normally not stored directly in `/etc/passwd`.



\---



\# Password Information



Password hashes and password-aging information are normally stored in:



```text

/etc/shadow

```



This file is restricted.



Example:



```bash

sudo cat /etc/shadow

```



Do not copy password hashes into public documentation or GitHub.



\---



\# Create a User



```bash

sudo useradd analyst

```



Set a password:



```bash

sudo passwd analyst

```



\---



\# Create User with Home Directory



Depending on the distribution and configuration:



```bash

sudo useradd -m analyst

```



The user's home directory may then be:



```text

/home/analyst

```



\---



\# Delete a User



```bash

sudo userdel analyst

```



To remove the user's home directory as well:



```bash

sudo userdel -r analyst

```



Use this carefully because user data may be permanently removed.



\---



\# Groups



Groups allow permissions to be assigned to multiple users.



Display groups for the current user:



```bash

groups

```



For another user:



```bash

groups analyst

```



\---



\# Group Information



Group information is stored in:



```text

/etc/group

```



View:



```bash

cat /etc/group

```



\---



\# Create a Group



```bash

sudo groupadd security

```



\---



\# Add User to a Group



```bash

sudo usermod -aG security analyst

```



Important:



```text

\-a = append

\-G = supplementary groups

```



Using `-G` without `-a` can unintentionally replace existing supplementary group memberships.



\---



\# Verify Group Membership



```bash

id analyst

```



or:



```bash

groups analyst

```



A new login session may be required before updated group membership is reflected everywhere.



\---



\# Remove User from a Group



On systems supporting `gpasswd`:



```bash

sudo gpasswd -d analyst security

```



\---



\# Root User



The root account has:



```text

UID 0

```



Check:



```bash

id root

```



Root has extensive privileges and should be used carefully.



\---



\# sudo



`sudo` allows authorised users to execute commands with elevated privileges.



Example:



```bash

sudo systemctl restart rsyslog

```



This allows an administrator to perform privileged actions without operating continuously as root.



\---



\# Check sudo Access



```bash

sudo -l

```



This displays the commands the current user is authorised to run through `sudo`.



\---



\# RHEL wheel Group



On RHEL-family systems, administrative users are commonly members of:



```text

wheel

```



Check:



```bash

groups <username>

```



Add a user where appropriate:



```bash

sudo usermod -aG wheel <username>

```



Administrative access should only be granted where required.



\---



\# sudo Configuration



The main sudo configuration is:



```text

/etc/sudoers

```



Additional configuration may exist under:



```text

/etc/sudoers.d/

```



Avoid editing `/etc/sudoers` directly with a normal text editor.



Use:



```bash

sudo visudo

```



`visudo` performs syntax checking before saving changes.



\---



\# File Permissions



Display file permissions:



```bash

ls -l

```



Example:



```text

\-rw-r----- 1 root security 2048 Aug 10 10:00 security.log

```



The permission section:



```text

\-rw-r-----

```



can be divided into:



```text

\-    rw-    r--    ---

|     |      |      |

Type Owner  Group  Others

```



\---



\# Permission Types



Linux uses three basic permission types:



```text

r = read

w = write

x = execute

```



\---



\# Permission Classes



Permissions apply to:



```text

u = user / owner

g = group

o = others

a = all

```



\---



\# Directory Permissions



Permissions have slightly different practical meanings on directories.



Generally:



```text

Read

=

List directory contents



Write

=

Create/delete entries, subject to other permissions



Execute

=

Traverse/access the directory

```



Directory permissions should therefore be considered carefully.



\---



\# chmod



`chmod` changes permissions.



Example:



```bash

chmod u+x script.sh

```



This adds execute permission for the owner.



\---



\# Add Group Read Permission



```bash

chmod g+r security.log

```



\---



\# Remove Permissions from Others



```bash

chmod o-rwx security.log

```



\---



\# Numeric Permissions



Permissions can also be represented numerically.



```text

Read    = 4

Write   = 2

Execute = 1

```



Common combinations:



```text

7 = rwx

6 = rw-

5 = r-x

4 = r--

0 = ---

```



\---



\# chmod 755



```bash

chmod 755 script.sh

```



Means:



```text

Owner:  rwx

Group:  r-x

Others: r-x

```



\---



\# chmod 644



```bash

chmod 644 document.txt

```



Means:



```text

Owner:  rw-

Group:  r--

Others: r--

```



\---



\# chmod 600



```bash

chmod 600 private-file

```



Means:



```text

Owner:  rw-

Group:  ---

Others: ---

```



This is useful for files that should only be accessible by their owner.



\---



\# chmod 700



```bash

chmod 700 private-script.sh

```



Means:



```text

Owner:  rwx

Group:  ---

Others: ---

```



\---



\# Avoid chmod 777



```bash

chmod 777 file

```



grants:



```text

rwx

```



to:



```text

Owner

Group

Everyone else

```



This is usually far more permissive than necessary.



Do not use `777` simply as a shortcut to solve a permissions problem.



\---



\# File Ownership



Display ownership:



```bash

ls -l

```



Example:



```text

\-rw-r----- 1 root security security.log

```



This indicates:



```text

Owner = root

Group = security

```



\---



\# chown



Change file owner:



```bash

sudo chown analyst file.txt

```



\---



\# Change Owner and Group



```bash

sudo chown analyst:security file.txt

```



\---



\# chgrp



Change only the group:



```bash

sudo chgrp security file.txt

```



\---



\# Recursive Ownership



```bash

sudo chown -R analyst:security /path/to/directory

```



`-R` applies the change recursively.



Use recursive permission or ownership changes carefully, especially on system directories.



\---



\# Recursive chmod



Example:



```bash

chmod -R 750 /path/to/directory

```



This can modify every object beneath a directory.



Before using `-R`, confirm exactly which files will be affected.



\---



\# Check Directory Permissions



Use:



```bash

ls -ld /path/to/directory

```



For example:



```bash

ls -ld /var/log

```



Using `-d` displays information about the directory itself rather than listing its contents.



\---



\# Permission Troubleshooting



If a process cannot access a file, check:



```bash

ls -l <file>

```



Then check the directory:



```bash

ls -ld <directory>

```



Also identify the user running the process.



Example:



```bash

ps aux | grep rsyslog

```



\---



\# namei



A useful permissions troubleshooting tool is:



```bash

namei -l /path/to/file

```



It displays permissions along the entire directory path.



This can reveal situations where the file itself has correct permissions but a parent directory prevents access.



\---



\# Service Accounts



Linux services often run under dedicated accounts.



Examples may include:



```text

Web services

Monitoring agents

Logging services

Database services

```



Dedicated service accounts help limit the privileges available to a compromised service.



\---



\# Check Which User Runs a Process



```bash

ps aux

```



Filter:



```bash

ps aux | grep rsyslog

```



or:



```bash

ps -ef | grep rsyslog

```



\---



\# systemd Service Identity



For a systemd service:



```bash

systemctl status <service>

```



The service definition may also specify:



```text

User=

Group=

```



Inspect a unit:



```bash

systemctl cat <service>

```



\---



\# Syslog Permissions



For a Syslog collector, the logging service must have sufficient permission to create or write the required log files.



Example path:



```text

/var/log/network/

```



Check:



```bash

ls -ld /var/log/network

```



and:



```bash

ls -l /var/log/network

```



Do not solve write problems by automatically granting permissions to everyone.



\---



\# Azure Agent Permissions



Security and monitoring agents often run with elevated service privileges because they require access to system telemetry.



When troubleshooting an agent, check:



```bash

systemctl status <service>

```



and identify the process owner:



```bash

ps aux | grep <process>

```



Avoid changing agent permissions unless the product documentation requires it.



\---



\# umask



`umask` controls the default permissions removed when new files and directories are created.



Check:



```bash

umask

```



Example:



```text

0022

```



The effective result depends on whether a file or directory is being created.



\---



\# Find Files by Owner



```bash

find /path -user analyst

```



Example:



```bash

sudo find /var/log -user root

```



\---



\# Find Files by Group



```bash

find /path -group security

```



\---



\# Find World-Writable Files



For an authorised security review:



```bash

find /path -type f -perm -0002

```



World-writable files may warrant review depending on their purpose and location.



Avoid running unnecessarily broad searches on systems where performance may be affected.



\---



\# Last Login Information



Check previous logins:



```bash

last

```



Current login information:



```bash

who

```



Failed-login data may be available through distribution-specific logs or commands depending on system configuration.



\---



\# Account Locking



A Linux account can be locked:



```bash

sudo passwd -l analyst

```



Unlock:



```bash

sudo passwd -u analyst

```



Account-locking behaviour should be tested carefully before applying it to administrative accounts.



\---



\# Password Status



```bash

sudo passwd -S analyst

```



This provides information about the password status of an account.



\---



\# Password Aging



Use:



```bash

sudo chage -l analyst

```



This can display:



```text

Last password change

Password expiration

Minimum password age

Maximum password age

Account expiration

```



\---



\# Change Password Aging



Example:



```bash

sudo chage -M 90 analyst

```



This sets a maximum password age of 90 days.



Password policy should follow organisational requirements rather than arbitrary values.



\---



\# Principle of Least Privilege



Users and services should receive only the access required to perform their function.



Instead of:



```text

Everyone

&#x20;  ↓

Full Access

```



prefer:



```text

User / Service

&#x20;     ↓

Only Required Permissions

```



This reduces the potential impact of compromised accounts or processes.



\---



\# Security Review Workflow



When reviewing permissions:



```text

Identify Resource

&#x20;     ↓

Check Owner

&#x20;     ↓

Check Group

&#x20;     ↓

Check Permissions

&#x20;     ↓

Identify Required Users

&#x20;     ↓

Remove Unnecessary Access

&#x20;     ↓

Test

&#x20;     ↓

Document

```



\---



\# Common Permission Problems



```text

Wrong owner

Wrong group

Missing execute permission

Parent directory inaccessible

File too restrictive

File too permissive

Service running as unexpected user

Incorrect sudo rights

Recursive chmod applied incorrectly

```



\---



\# Troubleshooting Permission Denied



If you receive:



```text

Permission denied

```



do not immediately use:



```bash

sudo

```



or:



```bash

chmod 777

```



Instead investigate:



```text

Who am I?

Who owns the file?

Which group owns it?

What are the permissions?

Can I traverse the parent directories?

Which user runs the application?

Is SELinux involved?

```



\---



\# SELinux Consideration



On RHEL systems, traditional Linux permissions are not always the only access-control mechanism.



SELinux may also affect access.



Check status:



```bash

getenforce

```



or:



```bash

sestatus

```



Therefore:



```text

Correct chmod/chown

```



does not always mean:



```text

Access will automatically succeed

```



SELinux context and policy may also need to be investigated.



\---



\# Useful Commands



```bash

whoami

id

who

w

groups

ls -l

ls -ld

chmod

chown

chgrp

useradd

userdel

usermod

groupadd

passwd

chage

sudo -l

visudo

namei -l

```



\---



\# Security Checklist



```text

\[ ] Unnecessary accounts removed or disabled

\[ ] Administrative access restricted

\[ ] Group memberships reviewed

\[ ] sudo permissions reviewed

\[ ] File ownership correct

\[ ] Sensitive files not world-readable

\[ ] World-writable files reviewed

\[ ] Service accounts use appropriate privileges

\[ ] Password/account policy reviewed

\[ ] SELinux considered

\[ ] Changes documented

```



\---



\# GitHub Security



Never publish:



```text

Passwords

Password hashes

Private keys

API tokens

SSH private keys

Real credentials

Sensitive account information

```



Use placeholders such as:



```text

<USERNAME>

<SERVER>

<GROUP>

```



when documentation contains sensitive information.



\---



\# Lessons Learned



\- Linux access control is based heavily on users, groups, ownership and permissions.

\- `id` is useful for quickly understanding a user's identity and group memberships.

\- `chmod` changes permissions while `chown` changes ownership.

\- Numeric permissions such as `644`, `600`, `700` and `755` should be understood rather than memorised blindly.

\- `chmod 777` is rarely an appropriate solution to an access problem.

\- Parent-directory permissions can prevent access even when the target file permissions appear correct.

\- `sudo` should be granted according to least privilege.

\- Service accounts should have only the permissions required for their function.

\- On RHEL, SELinux can affect access even when traditional Unix permissions appear correct.

\- Permission problems should be investigated before permissions are relaxed.


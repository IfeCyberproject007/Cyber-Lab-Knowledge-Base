\# Linux Navigation and File Commands



\## Overview



This document contains the most frequently used Linux commands for navigating the filesystem, managing files and directories, and viewing file contents.



\---



\## Show Current Directory



```bash

pwd

```



Shows your current working directory.



\---



\## List Files



```bash

ls

```



Lists files and folders.



\---



\## Detailed Listing



```bash

ls -l

```



Displays:



\- Permissions

\- Owner

\- Size

\- Date



\---



\## Show Hidden Files



```bash

ls -la

```



Shows hidden files and directories.



\---



\## Change Directory



```bash

cd foldername

```



Example:



```bash

cd /var/log

```



\---



\## Go Back One Directory



```bash

cd ..

```



\---



\## Go Home



```bash

cd \~

```



or



```bash

cd

```



\---



\## Go to Root Directory



```bash

cd /

```



\---



\## Create Folder



```bash

mkdir logs

```



\---



\## Create Nested Folders



```bash

mkdir -p backups/2026/August

```



\---



\## Create File



```bash

touch test.txt

```



\---



\## Copy File



```bash

cp file1 file2

```



\---



\## Copy Folder



```bash

cp -r folder1 folder2

```



\---



\## Move or Rename



```bash

mv oldname.txt newname.txt

```



\---



\## Delete File



```bash

rm file.txt

```



\---



\## Delete Folder



```bash

rm -r folder

```



\---



\## Force Delete



```bash

rm -rf folder

```



> Be careful with `rm -rf`.



\---



\## View File



```bash

cat file.txt

```



\---



\## View Beginning of File



```bash

head file.txt

```



\---



\## View End of File



```bash

tail file.txt

```



\---



\## Monitor Log File



```bash

tail -f /var/log/network/remote.log

```



\---



\## Search for File



```bash

find / -name rsyslog.conf

```



\---



\## Search Text



```bash

grep error logfile

```



\---



\## Clear Screen



```bash

clear

```



Shortcut:



```

Ctrl + L

```



\---



\## Command History



```bash

history

```



Repeat previous command



```bash

!!

```



Search history



```

Ctrl + R

```



\---



\# Useful Shortcuts



| Shortcut | Description |

|----------|-------------|

| Tab | Auto-complete |

| Ctrl + C | Stop command |

| Ctrl + Z | Suspend command |

| Ctrl + L | Clear screen |

| Ctrl + R | Search history |



\---



\# Notes



These are the Linux commands used most frequently when administering Red Hat Enterprise Linux servers and troubleshooting systems.


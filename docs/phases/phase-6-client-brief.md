# Phase 6 – the client brief (written like an Upwork job post)

Phase 6 is run as if a client had posted this job. Each Phase 6 step answers one point of the scope.

**Title:** Linux Server Hardening for 5 Ubuntu 22.04 Servers (firewall, SSH, patching, audit logging)

We run a small Linux environment of 5 Ubuntu 22.04 servers: a gateway/jump host, a web server (nginx), a database server (PostgreSQL), a file/log server (NFS + rsyslog) and a services server (Docker). A customer's security team has sent us a questionnaire, and we can't answer it today. We need an experienced Linux administrator to harden all five servers and document the before and after state.

| # | Scope of work | Phase 6 step |
|---|---|---|
| 1 | **Baseline audit:** open ports, firewall, SSH settings, pending updates, admin users, failed logins, Lynis score | 6.1 |
| 2 | **Patch management:** install outstanding security updates, reboot where required, confirm automatic updates, explain any server that fell behind | 6.2 |
| 3 | **SSH hardening:** keys only, no password login, no root login, named users only | 6.3 |
| 4 | **Host firewall:** default-deny; only needed ports, only from the hosts that need them | 6.4 |
| 4b | **Egress control:** servers reach the internet only through a forward proxy with an allow-list of required sites; denied requests are logged | 6.4b |
| 5 | **Brute-force protection:** fail2ban on the jump host | 6.5 |
| 6 | **Audit logging:** auditd on critical files (sudoers, SSH config, backups), forwarded to the log server | 6.6 |
| 7 | **Verification:** baseline and Lynis again, show the improvement | 6.7 |

**Deliverables:** before/after report per server · firewall rule table (server → port → source) · configs and scripts in Git (no secrets) · runbook (add a user, open a port, check patches, read the audit log) · 30-minute handover.

**Requirements:** Ubuntu/Debian hardening · ufw/iptables, OpenSSH, unattended-upgrades, fail2ban, auditd, rsyslog · snapshot before each change, rollback plan, no lock-outs · clear English documentation.

**Project details:** fixed price · about 1 week · intermediate · access via SSH jump host.

## Screening questions – my answers

1. **How do you avoid locking yourself out while changing SSH and the firewall?**
   Snapshot first. Keep a second SSH session (or the VM console) open the whole time. Test the new SSH config with `sshd -t` before reloading. Add the ufw rule that allows my own SSH path *before* `ufw enable`. Open a new session to prove access before closing the old one.
2. **How do you prove to an auditor who deleted a file?**
   auditd watches the file or folder (`-w /backup -p wa -k backup`). Each event records the user's original login ID (auid, which survives `sudo`), the command and the time. The logs are forwarded to the central log server, so deleting them on the server doesn't remove the proof. `ausearch -k backup -i` shows it in readable form.
3. **Which ports stay open on a PostgreSQL server, and to whom?**
   5432 only from the web/app server, 22 only from the jump host, and the monitoring exporter port only from the monitoring server. Everything else is denied. Plus `listen_addresses` and `pg_hba.conf` limited to the same hosts.
4. **Lynis or similar?**
   Yes: Lynis before and after on my 5-server lab. The before/after hardening index is in the Phase 6 report.

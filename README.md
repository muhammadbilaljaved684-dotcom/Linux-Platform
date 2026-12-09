# Acme Analytics: a hardened, observable and recoverable Linux platform

> **Status: in progress.** Built step by step in VMware. Each working day is documented in [`docs/progress/`](docs/progress/) with real screenshots of every result. Every step is explained twice: technically, and in plain words for non-specialists. Unfamiliar terms: see the [glossary](docs/glossary.md).

## What is built so far (Phases 1–4)

![What I built so far – Phases 1 to 4](docs/acme-built-so-far.png)

## Target architecture (all phases)

![Project 2 architecture](docs/project2-architecture.png)

## The problem

Acme Analytics runs a small web app on one server. Disks fill up without warning, backups depend on someone remembering, logs grow forever, admins SSH in from anywhere, nobody notices an outage until a customer emails, and nobody could rebuild the server the same way. The first enterprise customer's security questionnaire asks questions the team cannot answer.

My job as junior platform engineer: build a platform that is **recoverable, observable and least-privilege**, run it like a service desk, and document it.

## What I am building

| VM | Role (plain words) | Role (technical) | IP |
|---|---|---|---|
| gw01 | The gatekeeper – the only door to the internet | Gateway: NAT, iptables firewall, WireGuard VPN, Ansible control node | 192.168.60.1 |
| app01 | The shop window – runs the website | App server: nginx (the shop) | 192.168.60.10 |
| stor01 | The archive room – files, backups, logs | Storage: LVM, NFS, backups, central log server | 192.168.60.20 |
| svc01 | The help desk – tickets and inventory | Service desk: GLPI tickets, knowledge base, asset inventory (Docker) · monitoring server: Prometheus, Grafana, Alertmanager (Phase 5A, planned) | 192.168.60.40 |

## Start here

📖 **[The Day 1 story](docs/progress/day-01-story.md)** – the whole day told step by step: what I did, why, the real screenshot, and why it leads to the next step. Written so that non-specialists can follow it. Also as a document: [Project-2-Day-1-story.odt](docs/progress/Project-2-Day-1-story.odt).

## Where I am now

🚚 **Moved the lab to another laptop (1 Dec 2026):** [runbook](docs/runbooks/move-vms-to-another-laptop.md): 5 VMs, one USB stick, the problems and the fixes.

🎬 **The project in 90 seconds:** [linux-platform-so-far.mp4](docs/videos/linux-platform-so-far.mp4) – every phase, the problems I hit and how I fixed them.

🧾 **Cheat sheet:** [what makes a change survive a reboot](docs/persistence-cheatsheet.md)

📄 **Complete guide (Days 1–5, printable):** [Project-2-complete-so-far.pdf](docs/progress/Project-2-complete-so-far.pdf) · ⚡ **Quick guide** – story, commands, screenshots, final understanding only: [quick-guide.md](docs/quick-guide.md) · [PDF](docs/progress/Project-2-quick-guide.pdf)

**Phase 1A done for now – GLPI service desk on svc01, automatic inventory of all servers, first Change ticket** ([Day 3](docs/progress/day-03-2026-10-16.md) · [Day 4](docs/progress/day-04-2026-10-18.md)). **Phase 2 complete ✅** – LVM pool from empty disks, `/data` grown without downtime, NFS share to app01, backups with history and a tested restore, LVM snapshot rollback ([Day 4](docs/progress/day-04-2026-10-18.md) · [Day 5](docs/progress/day-05-2026-10-20.md)). **Phase 3 complete ✅** – job control with real customer uploads over NFS, a disk-full alert as a systemd timer, socket activation, a custom target, cron vs timer and a nightly backup that runs by itself ([Day 5](docs/progress/day-05-2026-10-20.md) · [Day 6](docs/progress/day-06-2026-10-21.md)). Phase 1 complete ✅ (snapshot `20-Network`) – Steps 1.5–1.9: SSH with keys from gw01 to every server; hard links, soft links and inodes proven (groundwork for the Phase 2 backups); named users, a team group and a no-login service account on app01; [Linux NAT vs cloud NAT](docs/nat-comparison.md) diagram.

| Phase | Topic | Status | Report |
|---|---|---|---|
| 0 | Know the system: kernel, boot, targets | 🟡 gw01 done | [Day 1, part 1](docs/progress/day-01-2026-10-13.md) |
| 1 | Network foundation: static IPs, routing, NAT, names, ports | ✅ Steps 1.1–1.9, snapshot taken | [Day 1, part 2](docs/progress/day-01-2026-10-13-part2-network.md) · [Day 2](docs/progress/day-02-2026-10-15.md) |
| 1A | Service desk: GLPI tickets and inventory | ✅ GLPI in Docker, inventory of all 4 servers, defaults locked, Change #1 (SLAs and categories added with the first tickets) | [Day 3](docs/progress/day-03-2026-10-16.md) · [Day 4](docs/progress/day-04-2026-10-18.md) |
| 2 | Storage: LVM, NFS, backups, snapshots | ✅ LVM pool, /data grown live, NFS share (access tested), tar/rsync backups with hard-linked versions, restore via ticket, LVM snapshot rollback | [Day 4](docs/progress/day-04-2026-10-18.md) · [Day 5](docs/progress/day-05-2026-10-20.md) |
| 2B | Software RAID 5 (mdadm) on stor01 + disk-failure and replacement drill with a `RaidDegraded` email alert – "remote hands" practice | ⏳ planned | [Plan](docs/phases/phase-2b-raid-disk-replacement.md) |
| 3 | Automation: systemd services and timers | ✅ job control with real uploads over NFS · disk-full alert (service + timer) · socket activation · `acme-stack.target` · cron vs timer · nightly versioned backup by timer with catch-up | [Day 5](docs/progress/day-05-2026-10-20.md) · [Day 6](docs/progress/day-06-2026-10-21.md) |
| 4 | Processes, signals, cgroups | ✅ Step 4.1 ✅ runaway process on app01 · Step 4.2 ✅ pipes (tar | pv | ssh stream to stor01; FIFO as reference) · Step 4.3 ✅ signals, lock, trap and a real archive queue system with a worker service on stor01 (FIFO, stop mid-job without loss, L1 → L2 escalation in GLPI, clean-up; L3 Problem open) · Step 4.4 ✅ how processes are born on app01 – PID pool, fork/exec/wait, getty → login → bash, orphan vs zombie (zombies as concept + reference) · Step 4.5 🟡 cgroups concept (CPU/memory limits, throttling, cache and swap, Docker/Kubernetes limits, container networking) · lab Step 1 ✅ cgroup tree on app01, where limits can be set and where they are stored · lab Step 2 ✅ hard memory limit (OOM killer) and soft limit (swap, no kill), how the OOM killer chooses (oom_score) · CPU limit ✅ CPUQuota – throttled, not killed · how Linux uses disk and RAM (boot, page cache, mounts, live vs permanent) · permanent limits on stor01 (archive-worker, proven after reboot) · first incident drill: deleted-but-open file (lsof +L1) · GLPI Incident #4 + L3 Problem · snapshot 50-processes – **Phase 4 complete** | [Day 7](docs/progress/day-07-2026-10-24.md) · [Day 8](docs/progress/day-08-2026-10-25.md) · [Day 9](docs/progress/day-09-2026-10-26.md) · [Day 10](docs/progress/day-10-2026-11-01.md) · [Day 11](docs/progress/day-11-2026-11-03.md) · [Day 12](docs/progress/day-12-2026-11-04.md) · [Day 13](docs/progress/day-13-2026-11-04.md) · [Phase 4 print copy](docs/progress/Project-2-Phase-4-complete.pdf) |
| 5 | Logging: journald, rsyslog, logrotate | ✅ Step 5.1 foundations ✅ – how Linux runs a program and reads a file: user/kernel space, system calls, process cards and file tables, inodes, map cache and page cache, CPU states (us/sy/wa/id), every vmstat column · warm-up on app01 ✅ (cache emptied and refilled, 212 cards in top) · link to the Phase 4 deleted-but-open drill · tickets #5 (slow first read), #6 (upload in RAM or on disk), #7 (saving waits for the disk) ✅ solved with proof – Step 5.1 done · Step 5.2 ✅ ticket #8: a script's own log lines with `logger` · new database server **db01** (PostgreSQL) + nginx on app01 – first SQL, app01 → db01 query ✅ · ticket #9 (shop froze) ✅ solved – app, kernel, database and network checked · Step 5.4 ✅ ticket #10: central logs on stor01 with rsyslog (app01 + db01 send over TCP 514 with a queue; stor01-down test passed) · Step 5.4b ✅ ticket #12: nginx logs to stor01 + `enable-central-logs.sh` setup script · Step 5.5 ✅ ticket #11: persistent journal with size limits (app01, db01, stor01) · Step 5.3 ✅ ticket #13: kernel messages – ring buffer, dmesg, /dev/kmsg, journalctl -k, central kernel.log · Step 5.6 ✅ ticket #14: logrotate rule for stor01's /var/log/remote (daily, keep 14, compress) – **Phase 5 complete** (5.7 eBPF ✅ [Day 21](docs/progress/day-21-2026-11-16.md)) · [runbook](docs/runbooks/slow-first-time-then-fast.md) | [Before Phase 5 – revision](docs/images/revision/before-phase-5.png) · [Day 14](docs/progress/day-14-2026-11-07.md) · [Day 14 study PDF](docs/progress/Project-2-Day-14-study.pdf) · [Day 15](docs/progress/day-15-2026-11-08.md) · [Day 16](docs/progress/day-16-2026-11-09.md) · [Day 17](docs/progress/day-17-2026-11-11.md) · [Day 18](docs/progress/day-18-2026-11-13.md) · [Day 19](docs/progress/day-19-2026-11-14.md) · [Day 20](docs/progress/day-20-2026-11-15.md) · [Day 21](docs/progress/day-21-2026-11-16.md) · [Tickets #8–#10 PDF](docs/progress/Project-2-Tickets-8-9-10.pdf) |
| 5A | Monitoring and alerting | 🟡 planned: story, architecture, steps 5A.1–5A.6 · tool options compared (Prometheus + Grafana, Datadog, Pixie, eBPF) · **Lab 1 eBPF ✅** (ticket #16: execsnoop, opensnoop, tcplife.bt, ebpf-report.sh, deletesnoop.bt) · **Lab 2 node_exporter ✅** (ticket #15: all 5 servers answer on :9100 – plus 3 repairs: VMware NAT, svc01 broken dpkg, db01 user) · **Lab 3 Prometheus ✅** (Docker on svc01, 6 targets UP, PromQL CPU per server) · **Lab 4 Grafana ✅** (Node Exporter Full dashboard, all 5 servers) · **Lab 5 alerts ✅** (4 rules + Alertmanager; gw01 disk 85.8 % FIRING, app01 down PENDING) – ticket #15 solved | [Before Phase 5A – revision](docs/images/revision/before-phase-5A.png) · [Phase 5A story and architecture](docs/images/phase-5a/00-phase-5a-story-architecture.png) · [Monitoring options PDF](docs/progress/Project-2-Phase-5A-monitoring-options.pdf) · [Labs plan PDF](docs/progress/Project-2-Phase-5A-monitoring-labs-plan.pdf) · [Day 21 – eBPF lab](docs/progress/day-21-2026-11-16.md) · [Day 22 – node_exporter, Prometheus, Grafana, alerts](docs/progress/day-22-2026-12-03.md) · [Phase 5/5A revision + practice case – 4 pages PDF](docs/progress/Project-2-Phase-5-and-5A-revision.pdf) · [Day 22 full walkthrough + query cookbook PDF](docs/progress/Project-2-Day-22-walkthrough.pdf) · [eBPF revision PDF](docs/progress/Project-2-eBPF-revision.pdf) · [Windows vs Linux – three levels](docs/images/phase-5a/04-windows-vs-linux-three-levels.png) · [CPU/RAM/disk/network zoom](docs/images/phase-5a/05-zoom-cpu-ram-disk-network.png) · [LinkedIn summary](docs/images/phase-5a/06-linkedin-task-manager-to-ebpf.png) |
| 5B | "Break it" drills: full disk, NFS down mid-backup, too many open files, packet loss – find the first cause (ticket #17) | ⏳ planned after 5A | [Plan](docs/phases/phase-5b-break-it-drills.md) · [Video of the idea](docs/videos/breaking-things-on-purpose.mp4) |
| 6 | Security hardening (ticket #19): baseline, patches, SSH keys only, ufw per server, fail2ban, auditd, Lynis before/after | 🟡 Step 6.1 baseline ✅ (firewall off and password login on everywhere, app01 54 security updates) | [Before Phase 6 – revision](docs/images/revision/before-phase-6.png) · [Plan](docs/phases/phase-6-security-hardening.md) · [Day 23](docs/progress/day-23-2026-12-04.md) |
| 6A | WireGuard VPN | ⏳ | |
| 6B | Vulnerability management: Greenbone/OpenVAS scan → patch → rescan | ⏳ | |
| 6C | Quantum-safe readiness: crypto inventory, hybrid post-quantum SSH and TLS, migration plan | ⏳ | [Plan](docs/phases/phase-6c-quantum-safe-readiness.md) |
| 6D | Single sign-on with Keycloak: OIDC (Grafana), SAML (GLPI), MFA, leaver test | ⏳ | [Plan](docs/phases/phase-6d-single-sign-on.md) |
| 7 | Publish the web service (DNAT) | ⏳ | |
| 7B | Business application: SuiteCRM (install, roles, SSO, backup and restore, monitoring, updates) | ⏳ | [Plan](docs/phases/phase-7b-business-application-crm.md) |
| 7A | Ansible: rebuild and joiner/leaver | ⏳ | |
| 8 | Acceptance tests and disaster drill | ⏳ | |

**Revision before each phase** (5 minutes – what the earlier phases give you): [1A](docs/images/revision/before-phase-1A.png) · [2](docs/images/revision/before-phase-2.png) · [3](docs/images/revision/before-phase-3.png) · [4](docs/images/revision/before-phase-4.png) · [5](docs/images/revision/before-phase-5.png) · [5A](docs/images/revision/before-phase-5A.png) · [6](docs/images/revision/before-phase-6.png)

### Achieved so far

- Baseline of kernel, drivers, memory and boot recorded; gw01 switched to server mode (`multi-user.target`).
- Static addressing on all three servers with netplan, verified after reboot.
- app01 and stor01 have **no direct internet connection**; all traffic goes through gw01 (IP forwarding + NAT + stateful firewall rule).
- Name resolution order (`/etc/hosts` before DNS) demonstrated.
- 10 issues found and documented with cause and fix (wrong file name, keyboard-layout paste corruption, adapter still connected, missing disks, …).

## Roadmap – what the finished project will show

| Area | Phase | Evidence planned |
|---|---|---|
| Service desk (ITIL): incidents, requests, changes, KB, inventory | 1A | Real GLPI tickets for every lab incident |
| Storage and tested backups | 2 | Restore drill, LVM snapshot rollback |
| Monitoring and alerting | 5A | Time from failure to alert, measured |
| Troubleshooting chained failures | 5B | Four planned breaks, first cause found, one postmortem each |
| Security hardening and VPN | 6, 6A | Firewall rules, SSH hardening, WireGuard access |
| Vulnerability management | 6B | Greenbone report before and after patching |
| Post-quantum readiness (EU roadmap: start by end of 2026) | 6C | Crypto inventory, `X25519MLKEM768` TLS and hybrid SSH proven, migration plan |
| Identity and access management (SSO) | 6D | Keycloak login for Grafana (OIDC) and GLPI (SAML), MFA, leaver removes all access |
| Business application administration (CRM) | 7B | SuiteCRM run like a company app: roles, SSO, tested restore, alert, update via Change ticket |
| Automation | 7A | Ansible rebuild of a server, timed; joiner/leaver playbook |
| Acceptance tests and disaster drill | 8 | Results table with measured numbers |

## Repository layout

```text
linux-platform/
  README.md                     this page
  docs/
    acme-built-so-far.png       what is built so far (Phases 1–4)
    project2-architecture.png   architecture diagram
    glossary.md                 plain-language explanation of every term
    progress/                   one technical report per working day
    images/day-01/              screenshots of every result
    videos/                     short animated walk-throughs of the lab
    phases/                     plans for the coming phases
    runbooks/                   how-tos, e.g. moving the VMs to another laptop
  scripts/
    server-report.sh            health report for one server (ABOUT / GOOD / BAD per block)
    enable-central-logs.sh      sets up central logging on any server (rsyslog, nginx, PostgreSQL, Docker)
    ebpf-report.sh              eBPF: 9 checks in one run – programs, files, CPU, disk, connections, failures
    tcplife.bt                  eBPF: every connection, how long it took, and the ones that failed
    deletesnoop.bt              eBPF: who deleted, renamed or emptied a file
    security-baseline.sh        Phase 6: how open is this server? ports, firewall, SSH, patches, users, logins
    windows/lab.ps1             turn all 5 VMs on / off / status with one command (VMware Workstation)
```

## Results

*Filled in with measured numbers after Phase 8: time to detect each alert, rebuild time, RTO/RPO, tickets handled.*

---

© 2026 Muhammad Bilal Javed. All rights reserved – you may read this project; copying or reuse is not permitted without written permission. See [LICENSE](LICENSE).

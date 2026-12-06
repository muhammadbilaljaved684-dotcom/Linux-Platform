# Phase 6 – Security hardening (ticket #19)

![Before Phase 6 – revision](../images/revision/before-phase-6.png)

![Phase 6 – story, architecture and steps](../images/phase-6/00-phase-6-story-architecture.png)

**Client brief (Upwork style):** [phase-6-client-brief.md](phase-6-client-brief.md)

**Ticket #19 (Sara):** "A customer's security questionnaire asks: which ports are open, who can log in and how, are patches applied, and can we prove who changed what? Today we can't answer any of it."

**Goal:** every server allows only what it needs · SSH by key only, no root login · security patches install by themselves · a permanent record of logins and changes · a security score before → after.

| Step | What | Proof |
|---|---|---|
| 6.1 | Baseline: open ports, firewall, SSH settings, patches, users, logins – [`security-baseline.sh`](../../scripts/security-baseline.sh) + Lynis score | report per server, score **before** |
| 6.2 | Install waiting security updates · `unattended-upgrades` on | 0 security updates waiting |
| 6.3 | SSH: keys only, `PermitRootLogin no`, `AllowUsers` | password login refused, key login works |
| 6.4 | ufw per server: default deny + only the allowed arrows | `nc -zv` – allowed ports open, others closed |
| 6.4b | Egress control: Squid forward proxy on gw01 with a website allow-list (apt, GitHub, Gmail) – other servers reach the internet only through it | an allowed site works, a random site is DENIED and logged |
| 6.5 | fail2ban on gw01 | an address blocked after 5 wrong logins |
| 6.6 | auditd: who deleted a log / changed sudoers → copy to stor01 | `ausearch` shows the user |
| 6.7 | Lynis again + ports = allowed list + GLPI Change closed | score **after** |

**Safety rule:** VMware snapshot first, and keep the server's VMware console open while changing SSH or the firewall.

**AWS twin:** security groups (= ufw rules) · Systems Manager Patch Manager (= unattended-upgrades) · CloudTrail (= auditd for the cloud account) · Inspector (= Lynis / OpenVAS).

## Host firewall vs AWS Security Group

![Host firewall (ufw) vs AWS Security Group](../images/phase-6/01-host-firewall-vs-security-group.png)

## Firewall vs proxy

![Firewall vs forward and reverse proxy](../images/phase-6/02-firewall-vs-proxy.png)

## Network guard vs server guard

![Three layers – AWS vs lab](../images/phase-6/03-three-layers-aws-vs-lab.png)

![Lab today: one zone – later: two zones](../images/phase-6/04-lab-one-zone-vs-two-zones.png)

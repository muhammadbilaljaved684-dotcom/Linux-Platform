# Phase 8A – Software RAID and a disk replacement ("remote hands" drill)

**Why this phase:** job ads for data-centre and field engineers (e.g. DDN storage "remote hands" via Park Place, HPC storage roles) ask for RAID, NAS/SAN, disk swaps, ESD and rack-and-stack. It sits next to Phase 8 (acceptance tests and disaster drill) – a dead disk is a disaster drill – and builds on what is already running: stor01 (Phase 2), NFS, Prometheus and email alerts (Phase 5A). It practises the software side of a disk replacement on stor01 and connects it to the monitoring from Phase 5A.

## Client brief (Upwork style)

**Title:** Add redundant storage to our file server and document a tested disk-replacement procedure

Our file and log server (stor01) keeps all central logs and backups on a single virtual disk. If that disk dies, we lose everything. We need a technician to add RAID 5 storage, move the shared data onto it, prove that one failed disk loses nothing, and write a step-by-step replacement procedure that an on-site technician can follow while remote support watches.

| # | Scope | Step |
|---|---|---|
| 1 | Add 3 extra disks to stor01 (VMware) and build a software RAID 5 with `mdadm` | 8A.1 |
| 2 | Create a filesystem on it, mount it at boot, put a test share on it (NFS, like a NAS) | 8A.2 |
| 3 | Monitoring: RAID state visible in Prometheus, alert `RaidDegraded` emails when a disk drops out | 8A.3 |
| 4 | Failure drill: mark one disk failed, prove the data is still readable, receive the alert | 8A.4 |
| 5 | Replacement: remove the failed disk, add a new one, watch the rebuild to 100 %, alert resolves | 8A.5 |
| 6 | Runbook: the disk-swap procedure in plain steps (identify → confirm with remote support → ESD → swap → verify rebuild → close ticket) | 8A.6 |

**Deliverables:** RAID 5 on stor01 that survives a reboot · `RaidDegraded` alert with FIRING and RESOLVED emails · screenshots of `/proc/mdstat` before, during and after the rebuild · disk-replacement runbook · GLPI ticket for the "failed disk".

**Requirements:** Linux storage basics (block devices, `lsblk`, `mdadm`, `mkfs`, `fstab`), NFS, Prometheus/Alertmanager, careful change process (VMware snapshot first).

## The picture

```
 stor01 (VM)
   sda  – system disk (Ubuntu)
   sdb ┐
   sdc ├─ md0 = RAID 5 (2 disks of data + 1 disk of parity, spread over all 3)
   sdd ┘      │
              └─ /srv/raid  (ext4, mounted at boot) ── NFS share ──► app01

 node_exporter :9100  → node_md_disks{state="active"} = 3
 Prometheus rule      → RaidDegraded when active < required
 Alertmanager         → email: [FIRING] RaidDegraded stor01 md0
```

## Steps (to run when we reach this phase)

| Step | Where | Command | What it tells us |
|---|---|---|---|
| 8A.1 | VMware | stor01 → Settings → Add → Hard Disk ×3 (2 GB each) · take a snapshot | 3 new empty disks |
| | stor01 | `lsblk` | the new disks, e.g. `sdb sdc sdd`, no partitions |
| | stor01 | `sudo apt install -y mdadm` · `sudo mdadm --create /dev/md0 --level=5 --raid-devices=3 /dev/sdb /dev/sdc /dev/sdd` | RAID 5 starts building |
| | stor01 | `cat /proc/mdstat` | `md0 : active raid5 … [3/3] [UUU]` = 3 of 3 disks up |
| 8A.2 | stor01 | `sudo mkfs.ext4 /dev/md0` · `sudo mkdir -p /srv/raid` · `sudo mount /dev/md0 /srv/raid` | usable space ≈ 2 of the 3 disks |
| | stor01 | `sudo mdadm --detail --scan | sudo tee -a /etc/mdadm/mdadm.conf` · `sudo update-initramfs -u` · add `/dev/md0 /srv/raid ext4 defaults,nofail 0 2` to `/etc/fstab` | RAID and mount come back after reboot |
| 8A.3 | svc01 | update `alerts.yml` from GitHub, restart Prometheus | rule `RaidDegraded` listed on `localhost:9090/alerts` |
| | Prometheus | query `node_md_disks{host="stor01"}` | active 3 · failed 0 |
| 8A.4 | stor01 | write a test file, then `sudo mdadm /dev/md0 --fail /dev/sdc` | `/proc/mdstat` shows `[3/2] [U_U]` – degraded, file still readable |
| | browser / mail | `localhost:9090/alerts` · inbox | RaidDegraded FIRING → email |
| 8A.5 | stor01 | `sudo mdadm /dev/md0 --remove /dev/sdc` · (VMware: replace the disk, or reuse it) · `sudo mdadm /dev/md0 --add /dev/sdc` | rebuild starts |
| | stor01 | `watch cat /proc/mdstat` | `recovery = 37.5% … finish=…` → back to `[UUU]` |
| | mail | inbox | RaidDegraded RESOLVED |
| 8A.6 | GitHub | runbook + GLPI ticket | the procedure a field technician follows |

## Words

- **RAID 5:** data and a "parity" checksum spread over 3+ disks. Any one disk can die and the data can be rebuilt from the others.
- **Degraded:** RAID running with a disk missing. Still works, but one more failure loses data, so replace quickly.
- **Rebuild / resync:** the new disk is filled from the others. Slow on big disks (hours).
- **NAS vs SAN:** NAS shares *files* over the normal network (our NFS share); SAN gives servers raw *disk space* over a storage network (iSCSI, Fibre Channel, InfiniBand).
- **Remote hands:** an on-site technician who swaps the part while a remote expert watches the system and confirms each step.
- **ESD:** static electricity from your body can kill parts – wear a wrist strap when touching real hardware.

**Outcome for the CV:** "Built Linux software RAID 5 (mdadm) on a file server, simulated a disk failure with a Prometheus alert by email, replaced the disk and monitored the rebuild; wrote the disk-replacement runbook."

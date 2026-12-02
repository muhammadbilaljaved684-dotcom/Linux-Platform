# Runbook – move VMware VMs to another laptop (2026-12-01)

| | |
|---|---|
| **Why** | The ThinkPad (8 GB RAM, borrowed from the university) was at 92 % RAM with 5 VMs. The VMs moved to my own Acer Aspire 3 (Ryzen). |
| **What moved** | gw01, app01, db01, stor01, svc01, with their snapshots, about 15 GB each |
| **How** | One VM at a time over a 28.9 GB USB stick (exFAT). The network share between the laptops refused the login. |
| **Script** | [scripts/windows/lab.ps1](../../scripts/windows/lab.ps1): start, stop or status for all VMs with one command |
| **Status** | all 5 copied with FAILED 0 · `vmrun list` = 5 running on the Acer ✅ · ThinkPad → Acer (ssh key) → gw01 → all 4 servers answer ✅ |

![Moving the 5 lab servers to another laptop](../images/vm-migration/00-move-vms-to-new-laptop.png)

## Final paragraph

A VMware VM is just **a folder of files**. `name.vmx` is the recipe (CPU, RAM, network cards, which disk) and is the file VMware opens. `name.vmdk` is the hard disk with Ubuntu and every config. The `-00000x.vmdk` and `.vmsn` files are the snapshots, and `.nvram` holds the BIOS settings. Moving a VM means copying that folder, but only when the VM is **really off**. A `.vmem` file in the folder is the RAM of a running or suspended VM. That happened with db01: the database disk was copied while it was in use, and a VM suspended on an Intel CPU won't resume on a Ryzen. So the rule is **`sudo poweroff` in the VM, close VMware, then copy**. `robocopy` copies the folder, skips the `*.lck` "in use" folders, and ends with a table where **FAILED 0** is the only number to check. The stick had to be **exFAT**, because FAT32 stops at 4 GB per file and app01's disk is 8.9 GB (ERROR 87). The stick's letter was **E:** on one laptop and **D:** on the other (ERROR 3 "path not found"). Four VMs didn't fit on 28.9 GB, so it went **one VM at a time**, and `/MOV` on the Acer moved the files off the stick so it was empty for the next one. Nothing was deleted on the ThinkPad until all five ran on the Acer. On the Acer, `vmrun start … nogui` turns a VM **fully on**, just without a window, which saves RAM. `lab.ps1 start` does this for all five, router first, 20 seconds apart, and `vmrun list` shows **Total running VMs: 5**. vmrun doesn't add VMs to VMware's Library, so open each `.vmx` once with File → Open. On the first start, answer **"I Copied It"**, so the copy gets a new hardware ID. Finally, `ping -c` is Linux; Windows uses `ping -n`. The real network test runs **inside app01**, because the Acer itself is not on the lab network VMnet2.

## The move – generic commands (change only the names)

Set these once per cmd window (old laptop → stick → new laptop):

```cmd
set VM=gw01
set SRC=C:\Users\%USERNAME%\Documents\Virtual Machines
set STICK=E:
```

| Where | Command | What it tells us |
|---|---|---|
| any laptop | `wmic logicaldisk get name,volumename,size` | which letter the stick has on this laptop |
| inside the VM | `sudo poweroff` | VMware shows **Powered off**, so no `.vmem` file is left |
| old laptop | `robocopy "%SRC%\%VM%" "%STICK%\%VM%" /E /Z /XD *.lck /R:1 /W:1` | **FAILED 0**, and the file list has **no .vmem** |
| new laptop | `robocopy "%STICK%\%VM%" "C:\Vms\%VM%" /E /MOV /R:2 /W:5` | **FAILED 0**; the files are on the new laptop and the stick is empty again |

On the new laptop, set `STICK` to that laptop's letter (here `D:`). Then do the next VM with `set VM=app01`, and so on.

**Then, once per VM, on the new laptop:** VMware Workstation → **File → Open → `C:\Vms\gw01\gw01.vmx`** → Power on → **"I Copied It"**.

**Network:** the VMs use **VMnet2** (host-only, 192.168.60.0/24, DHCP off). Copy its settings from the old laptop's **Edit → Virtual Network Editor**.

## Every day – lab.ps1

```powershell
powershell -ExecutionPolicy Bypass -File C:\Vms\lab.ps1 start     # all on: gw01 → stor01 → db01 → app01 → svc01
powershell -ExecutionPolicy Bypass -File C:\Vms\lab.ps1 status    # Total running VMs: 5
powershell -ExecutionPolicy Bypass -File C:\Vms\lab.ps1 stop      # clean shutdown, router last → 0
```

Download it once:

```cmd
curl -o C:\Vms\lab.ps1 https://raw.githubusercontent.com/muhammadbilaljaved684-dotcom/Linux-Platform/main/scripts/windows/lab.ps1
```

End the day with `stop`, not by closing the lid. A closed lid suspends the VMs and leaves `.vmem` files.

## Check after the move (inside app01)

```bash
ping -c 2 192.168.60.1     # app01 reaches gw01 (router)
ping -c 2 192.168.60.30    # app01 reaches db01
ping -c 2 192.168.60.20    # app01 reaches stor01
```

## Problems and fixes

| Problem | Cause | Fix |
|---|---|---|
| ERROR 87 on files over 4 GB | stick was FAT32 | format the stick as **exFAT** |
| `net use` error 86 | the share refused the login (Microsoft account / PIN) | used the USB stick instead |
| ERROR 3 "path not found" | the stick is E: on one laptop and D: on the other | check the letter with `wmic logicaldisk` |
| stick full | 4 VMs > 28.9 GB | one VM at a time, `/MOV` on the new laptop |
| 2 GB `.vmem` file copied | db01 was still on | Ctrl+C, `sudo poweroff`, copy again |
| VMware Library empty | vmrun starts VMs without adding them | File → Open each `.vmx` once |
| `ping: bad value for option -c` | Linux ping option typed in Windows | Windows: `ping -n 2`; the real test runs inside the VMs |

## Type 1 or type 2 – where the lab can run

![3 ways to run the lab](../images/vm-migration/01-three-ways-to-run-the-lab.png)

Proxmox and ESXi **are** the operating system, so they replace Windows and need a dedicated machine with a network cable. VMware Workstation is a program on Windows and works over Wi-Fi, which is why the lab stays on Workstation for now.

## Reaching the lab from the other laptop

![All the ways to reach the lab](../images/vm-migration/02-ways-to-connect.png)

## The same move on Proxmox and ESXi

![Moving VMs on 3 platforms](../images/vm-migration/03-migration-on-3-platforms.png)

## Working from the other laptop (done 2026-12-02)

| Where | Command | What it tells us |
|---|---|---|
| Acer, once (admin) | `Add-WindowsCapability -Online -Name OpenSSH.Server~~~~0.0.1.0; Start-Service sshd; Set-Service sshd -StartupType Automatic` | Windows now accepts ssh logins |
| Acer, once | Power Options → when I close the lid → Plugged in: **Do nothing** · `powercfg /change standby-timeout-ac 0` | lid closed, charger in → the VMs keep running |
| ThinkPad, once | `ssh-keygen -t ed25519`, then `type …\id_ed25519.pub \| ssh lab@ACER "more >> C:\ProgramData\ssh\administrators_authorized_keys"` | the key is on the Acer → no password from now on |
| ThinkPad | `ssh ACER-USER@ACER` | prompt `…@MARYAM` = you are on the Acer |
| Acer | `vmrun getGuestIPAddress C:\Vms\gw01\gw01.vmx` | gw01's address on VMware's NAT network (192.168.45.x) |
| ThinkPad | `ssh -J ACER-USER@ACER bilal_001@GW01-NAT-ADDRESS` | straight to gw01 in one step |
| gw01 | ping loop over .10 .20 .30 .40 | **4 × OK**: the lab network works on the new laptop |

Problems on the way: the Microsoft-account user refused its PIN over ssh (fixed with an ssh key), `SHA256:…` is only the key's fingerprint (the key is the `ssh-ed25519 AAAA…` line in the `.pub` file), and in PowerShell a quoted program path needs `&` in front.

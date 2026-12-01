# lab.ps1 - turn all lab VMs on or off with one command (VMware Workstation, Windows)
# Project 2 - Acme Analytics Linux platform
#
#   powershell -ExecutionPolicy Bypass -File C:\Vms\lab.ps1 start    # all VMs on  (gw01 first)
#   powershell -ExecutionPolicy Bypass -File C:\Vms\lab.ps1 stop     # all VMs off (proper shutdown, gw01 last)
#   powershell -ExecutionPolicy Bypass -File C:\Vms\lab.ps1 status   # which VMs are running
#
# "nogui" = the VM runs with no window. It is fully ON (same as the green Power on button).
# To see a running VM's screen: VMware Workstation -> File -> Open -> C:\Vms\<name>\<name>.vmx (once).
# For another lab, change only the two lines below.

param([ValidateSet("start","stop","status")][string]$Action = "status")

$VmFolder = "C:\Vms"                                    # one folder per VM: C:\Vms\gw01\gw01.vmx
$Vms      = "gw01","stor01","db01","app01","svc01"      # start order: router first, then storage, database, apps

$vmrun = "C:\Program Files (x86)\VMware\VMware Workstation\vmrun.exe"
if (-not (Test-Path $vmrun)) { Write-Host "vmrun not found - is VMware Workstation installed?"; exit 1 }

switch ($Action) {
  "start" {
    foreach ($v in $Vms) {
      Write-Host "Starting $v ..."
      & $vmrun -T ws start "$VmFolder\$v\$v.vmx" nogui
      Start-Sleep -Seconds 20                           # let it boot before the next one
    }
  }
  "stop" {
    [array]::Reverse($Vms)                              # stop in reverse order: apps first, router last
    foreach ($v in $Vms) {
      Write-Host "Stopping $v ..."
      & $vmrun -T ws stop "$VmFolder\$v\$v.vmx" soft    # soft = clean shutdown, like sudo poweroff
    }
  }
}
& $vmrun list                                           # start: 5 running · stop: 0 running

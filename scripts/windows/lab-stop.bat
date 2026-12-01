@echo off
rem lab-stop.bat - shut down all 5 lab VMs properly (like sudo poweroff), in reverse order
set VMRUN="C:\Program Files (x86)\VMware\VMware Workstation\vmrun.exe"
for %%v in (svc01 app01 db01 stor01 gw01) do (
  echo Stopping %%v ...
  %VMRUN% -T ws stop "C:\Vms\%%v\%%v.vmx" soft
)
echo.
echo Still running (should be 0):
%VMRUN% list

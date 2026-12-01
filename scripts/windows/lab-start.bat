@echo off
rem lab-start.bat - start all 5 lab VMs in the background (no VMware windows = less RAM)
rem Order matters: gw01 (router) first, stor01 (logs) and db01 before the services that use them.
set VMRUN="C:\Program Files (x86)\VMware\VMware Workstation\vmrun.exe"
for %%v in (gw01 stor01 db01 app01 svc01) do (
  echo Starting %%v ...
  %VMRUN% -T ws start "C:\Vms\%%v\%%v.vmx" nogui
  timeout /t 20 /nobreak >nul
)
echo.
echo Running VMs:
%VMRUN% list

#!/bin/bash
# security-baseline.sh – "how open is this server?" in one run (Phase 6, Step 6.1, ticket #19)
# Project 2 – Acme Analytics Linux platform
#
# Run:  sudo bash security-baseline.sh          (read-only: it changes nothing)
# Saves the report to ~/security-baseline-<host>-<date>.txt of the user who ran sudo.
# Run it again after Phase 6 and compare: every BAD line should have become GOOD.

if [ "$(id -u)" -ne 0 ]; then echo "Please run with sudo:  sudo bash $0"; exit 1; fi

HOME_DIR=/root; [ -n "$SUDO_USER" ] && HOME_DIR=$(getent passwd "$SUDO_USER" | cut -d: -f6)
OUT="$HOME_DIR/security-baseline-$(hostname)-$(date +%Y-%m-%d-%H%M).txt"

{
echo "SECURITY BASELINE – $(hostname) – $(date '+%Y-%m-%d %H:%M %Z') – $(lsb_release -ds 2>/dev/null) – kernel $(uname -r)"

echo; echo "== 1. OPEN PORTS – who listens, on which address (0.0.0.0 / [::] = reachable from the network) =="
ss -tulpnH 2>/dev/null | awk '{printf "  %-4s %-28s %s\n",$1,$5,$7}' | sed 's/users:((//; s/))//'
echo "  -> every line on 0.0.0.0 or [::] must be on the allowed list; 127.0.0.x = only this machine (fine)"

echo; echo "== 2. FIREWALL (ufw) =="
if command -v ufw >/dev/null; then ufw status verbose | sed 's/^/  /'; else echo "  ufw not installed"; fi
ufw status 2>/dev/null | grep -q "Status: active" && echo "  GOOD: firewall on" || echo "  BAD: firewall off – every open port above is reachable"

echo; echo "== 3. SSH SETTINGS (what sshd really uses) =="
SSHD=$(sshd -T 2>/dev/null)
echo "$SSHD" | grep -E '^(permitrootlogin|passwordauthentication|pubkeyauthentication|kbdinteractiveauthentication|maxauthtries|x11forwarding|allowusers) ' | sed 's/^/  /'
echo "$SSHD" | grep -q '^passwordauthentication no' && echo "  GOOD: passwords off (keys only)" || echo "  BAD: password login allowed – can be guessed"
echo "$SSHD" | grep -qE '^permitrootlogin (no|prohibit-password|without-password)' && echo "  GOOD: root can't log in with a password" || echo "  BAD: root may log in with a password"

echo; echo "== 4. PATCHES =="
apt-get -s upgrade 2>/dev/null | grep -c '^Inst' | xargs echo "  packages waiting:"
apt-get -s upgrade 2>/dev/null | grep '^Inst' | grep -ci security | xargs echo "  of these security updates:"
echo "  unattended-upgrades: $(systemctl is-enabled unattended-upgrades 2>/dev/null || echo missing)"
grep -h 'Unattended-Upgrade "1"' /etc/apt/apt.conf.d/20auto-upgrades >/dev/null 2>&1 && echo "  GOOD: automatic security updates on" || echo "  BAD: automatic updates off"
[ -f /var/run/reboot-required ] && echo "  NOTE: reboot required (a new kernel or library waits)" || echo "  no reboot required"

echo; echo "== 5. WHO CAN DO WHAT =="
echo "  accounts with a login shell: $(awk -F: '$7 ~ /(bash|sh|zsh)$/ {print $1}' /etc/passwd | tr '\n' ' ')"
echo "  sudo group: $(getent group sudo | cut -d: -f4)"
echo "  accounts with an empty password: $(awk -F: '($2=="") {print $1}' /etc/shadow | tr '\n' ' ')(should be none)"

echo; echo "== 6. LOGIN ATTEMPTS (last 7 days) =="
echo "  failed SSH passwords: $(journalctl -u ssh --since '-7 days' 2>/dev/null | grep -c 'Failed password')"
echo "  successful SSH logins: $(journalctl -u ssh --since '-7 days' 2>/dev/null | grep -c 'Accepted ')"
echo "  last 5 logins:"; last -n 5 -w 2>/dev/null | head -5 | sed 's/^/    /'

echo; echo "== 7. RECORDS AND PROTECTION =="
echo "  auditd (permanent record of changes): $(systemctl is-active auditd 2>/dev/null)"
echo "  fail2ban (blocks password guessers):  $(systemctl is-active fail2ban 2>/dev/null)"
echo "  logs sent to stor01: $(grep -rhs '@@\?192.168.60.20\|target="192.168.60.20"' /etc/rsyslog.d/ /etc/rsyslog.conf >/dev/null && echo yes || echo 'no (or this is stor01)')"
echo; echo "== END =="
} | tee "$OUT"
[ -n "$SUDO_USER" ] && chown "$SUDO_USER": "$OUT"
echo "Saved: $OUT"

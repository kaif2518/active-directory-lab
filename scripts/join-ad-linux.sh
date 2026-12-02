#!/usr/bin/env bash
# ==============================================================================
# Ubuntu Server 24.04 Active Directory Integration Script (SSSD + Realmd + Kerberos)
# Author: Mohammed Kaif (github.com/kaif2518)
# Target Domain: lab.local (DC01 @ 10.0.2.10)
# ==============================================================================

set -euo pipefail

DOMAIN="lab.local"
DC_IP="10.0.2.10"
AD_ADMIN="Administrator"
AD_SUDO_GROUP="helpdesk"

echo "[*] Installing Active Directory, SSSD, and Kerberos packages..."
sudo apt update
sudo DEBIAN_FRONTEND=noninteractive apt install -y \
  realmd sssd sssd-tools libnss-sss libpam-sss adcli \
  samba-common-bin oddjob oddjob-mkhomedir krb5-user

echo "[*] Routing .local unicast DNS queries to Domain Controller ($DC_IP)..."
sudo mkdir -p /etc/systemd/resolved.conf.d
cat <<EOF | sudo tee /etc/systemd/resolved.conf.d/ad.conf >/dev/null
[Resolve]
DNS=$DC_IP
Domains=$DOMAIN
EOF
sudo systemctl restart systemd-resolved

echo "[*] Discovering domain $DOMAIN..."
sudo realm discover "$DOMAIN"

echo "[*] Joining $DOMAIN (enter AD Administrator password when prompted)..."
sudo realm join -U "$AD_ADMIN" "$DOMAIN"

echo "[*] Enabling automatic home directory creation on first AD logon..."
sudo pam-auth-update --enable mkhomedir

echo "[*] Simplifying AD usernames in /etc/sssd/sssd.conf (dropping @lab.local suffix)..."
sudo sed -i 's/use_fully_qualified_names = True/use_fully_qualified_names = False/' /etc/sssd/sssd.conf
sudo sed -i 's|fallback_homedir = /home/%u@%d|fallback_homedir = /home/%u|' /etc/sssd/sssd.conf
sudo systemctl restart sssd

echo "[*] Configuring sudo RBAC for Active Directory group: $AD_SUDO_GROUP..."
echo "%${AD_SUDO_GROUP} ALL=(ALL:ALL) ALL" | sudo tee "/etc/sudoers.d/ad-${AD_SUDO_GROUP}" >/dev/null
sudo chmod 0440 "/etc/sudoers.d/ad-${AD_SUDO_GROUP}"
sudo visudo -cf "/etc/sudoers.d/ad-${AD_SUDO_GROUP}"

echo "[+] Linux host successfully integrated into Active Directory ($DOMAIN)!"

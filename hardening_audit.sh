#!/bin/bash

# =================================================================
# Script Name:  hardening_audit.sh
# Description:  Basic Security Audit and Hardening Check for Linux
# Author:       CIA-WeB
# =================================================================

# Farben für die Ausgabe
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${YELLOW}====================================================${NC}"
echo -e "${YELLOW}       STARTING LOCAL LINUX SECURITY AUDIT          ${NC}"
echo -e "${YELLOW}====================================================${NC}"

# 1. Root Check (Ein Analyst arbeitet sauber)
if [ "$EUID" -ne 0 ]; then
  echo -e "${RED}[!] Bitte als Root ausführen (sudo ./hardening_audit.sh)${NC}"
  exit 1
fi

# 2. Firewall Check (UFW)
echo -e "\n[*] Überprüfe Firewall-Status (UFW)..."
if command -v ufw >/dev/null 2>&1; then
    UFW_STATUS=$(ufw status | grep -i "active")
    if [[ $UFW_STATUS == *"active"* ]]; then
        echo -e "${GREEN}[+] OK: Firewall ist aktiv.${NC}"
    else
        echo -e "${RED}[-] WARNUNG: Firewall ist DEAKTIVIERT!${NC}"
    fi
else
    echo -e "${YELLOW}[?] INFO: UFW ist nicht installiert.${NC}"
fi

# 3. Check für kritische Datei-Berechtigungen
echo -e "\n[*] Überprüfe Berechtigungen von /etc/shadow (Passwort-Hashes)..."
SHADOW_PERM=$(stat -c "%a" /etc/shadow)
if [ "$SHADOW_PERM" -eq 600 ] || [ "$SHADOW_PERM" -eq 000 ] || [ "$SHADOW_PERM" -eq 640 ]; then
    echo -e "${GREEN}[+] OK: /etc/shadow hat sichere Berechtigungen ($SHADOW_PERM).${NC}"
else
    echo -e "${RED}[-] WARNUNG: /etc/shadow ist zu offen konfiguriert ($SHADOW_PERM)!${NC}"
fi

# 4. Überprüfung auf ungenutzte offene Ports (Netstat/SS)
echo -e "\n[*] Offene Listening-Ports (Netzwerk-Sichtbarkeit):"
ss -tuln | grep LISTEN

echo -e "\n${YELLOW}====================================================${NC}"
echo -e "${YELLOW}                AUDIT BEENDET                       ${NC}"
echo -e "${YELLOW}====================================================${NC}"

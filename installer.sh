#!/bin/bash

set -euo pipefail
DIR="$(cd "$(dirname "$0")" && pwd)"

if [ "$EUID" -ne 0 ]; then
  echo "[ERREUR] Ce script doit être lancé en root (via sudo)."
  exit 1
fi

echo "=== Début de l'installation de l'environnement Chiffres & Co ==="

apt-get update && apt-get install -y fail2ban nftables

echo "[+] Création des comptes, groupes, dossiers et ACL"
if [ -f "$DIR/creer_comptes.sh" ]; then
  chmod +x "$DIR/creer_comptes.sh" 
  bash "$DIR/creer_comptes.sh"
fi

echo "[+] Configuration de la sécurité (SSH, Nftables, Fail2ban).."
sed -i 's/^#\?PasswordAuthentication .*/PasswordAuthentication no/' /etc/ssh/sshd_config
sed -i 's/^#\?PermitRootLogin .*/PermitRootLogin no/' /etc/ssh/sshd_config
sed -i 's/^#\?MaxAuthTries .*/MaxAuthTries 4/' /etc/ssh/sshd_config

if ! grep -q "^AllowGroups" /etc/ssh/sshd_config; then
  echo "AllowGroups acces_ssh" >> /etc/ssh/sshd_config
fi
systemctl restart ssh || systemctl restart sshd
echo "[+] Configuration de Nftables et Fail2ban"

cat << 'EOF' > /etc/nftables.conf

flush ruleset 
table inet filter {
    chain input {
        type filter hook input priority filter; policy drop;
        iif "lo" accept
        ct state established, related accept
        tcp dport 22 accept
    }
    chain forward {
        type filter hook forward priority filter; policy drop;
    }
    chain output {
        type filter hook output priority filter; policy accept;
    }
}
EOF

systemctl enable --now nftables
systemctl restart nftables
systemctl enable --now fail2ban
systemctl restart fail2ban

echo "[+] Sécurisation de analyse_logs.sh et droits sudo pour support..."
cp "$DIR/analyse_logs.sh" /usr/local/bin/analyse_logs.sh
chown root:root /usr/local/bin/analyse_logs.sh
chmod 700 /usr/local/bin/analyse_logs.sh

cat << 'EOF' > /etc/sudoers.d/support_analyse
support ALL=(root) NOPASSWD: /usr/local/bin/analyse_logs.sh
EOF
chmod 440 /etc/sudoers.d/support_analyse

echo "[+] Activation des mises à jour automatiques..."
cat << 'EOF' > /etc/apt/apt.conf.d/20auto-upgrades
APT::Periodic::Update-Package-Lists "1";
APT::Periodic::Unattended-Upgrade "1";
EOF

echo "[+] Configuration des sauvegardes..."
mkdir -p /mnt/second_disque/sauvegardes
chmod 700 /mnt/second_disque/sauvegardes

if [ -f "$DIR/sauvegarde.sh" ]; then
  cp "$DIR/sauvegarde.sh" /usr/local/bin/sauvegarde.sh
  chmod +x /usr/local/bin/sauvegarde.sh
fi

  echo "0 2 * * * root /usr/local/bin/sauvegarde.sh" > /etc/cron.d/sauvegarde_chiffres
  chmod 644 /etc/cron.d/sauvegarde_chiffres

echo "=== Installation terminée avec succès ! ==="

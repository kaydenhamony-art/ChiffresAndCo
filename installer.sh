#!/bin/bash

set -euo pipefail

if [ "$EUID" -ne 0 ]; then
  echo "[ERREUR] Ce script doit être lancé en root (via sudo)."
  exit 1
fi

echo "=== Début de l'insatllation de l'environnement Chiffres & Co ==="

echo "[+] Création des comptes, groupes, dossiers et ACL"
chmod +x /home/kayden/projet/creer_comptes.sh
/home/kayden/projet/creer_comptes.sh

echo "[+] Configuration de la sécurité (SSH, Nftables, Fail2ban).."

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

systemctl restart ssh 
systemctl enable --now nftables
systemctl restart nftables
systemctl enable --now fail2ban
systemctl restart fail2ban

echo "[+] Sécurisation de analyse_logs.sh et droits sudo pour support..."
cp /home/kayden/projet/analyse_logs.sh /usr/local/bin/analyse_logs.sh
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

if ! crontab -l 2>/dev/null | grep -q "sauvegarde.sh"; then
    (crontab -l 2>/dev/null; echo "0 2 * * * /home/kayden/projet/sauvegarde.sh") | crontab -
fi

echo "=== Installation terminée avec succès ! ==="

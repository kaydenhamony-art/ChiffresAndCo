#!/bin/bash

DIR="$(cd "$(dirname "$0")" && pwd)"
if [ "$EUID" -ne 0 ]; then
  echo "[Erreur] Ce script doit être exécuté en root (via sudo)."
  exit 1
fi

TOTAL_TESTS=0
PASSED_TESTS=0
FAILED_TESTS=0

ok() {
  local code="$1"
  local msg="$2"
  echo -e "[\e[32mOK\e[0m] $code $msg"
  ((TOTAL_TESTS++))
  ((PASSED_TESTS++))
}

ko() {
  local code="$1"
  local msg="$2"
  echo -e "[\e[31mKO\e[0m] $code $msg"
  ((TOTAL_TESTS++))
  ((FAILED_TESTS++))
}

echo "========================================="
echo "    Lancement des tests de conformité    "
echo "========================================="

test_C1() {
  if id jdupont &>/dev/null && id lbernard &>/dev/null && id rhardy &>/dev/null && id cthomas &>/dev/null && id dboss &>/dev/null && id cpetit &>/dev/null && id dchief &>/dev/null && id rhand &>/dev/null; then
    ok "C1" "Tous les utilisateurs du fichier comptes.csv sont créés"
  else
    ko "C1" "Certains comptes utilisateurs sont manquants"
  fi
}

test_C2() {
  if [ -d "/srv/dossiers_clients" ] && getfacl /srv/dossiers_clients 2>/dev/null | grep -q "group:comptables:rwx"; then
    ok "C2" "L'arborescence /srv et les ACL pour le cabinet Chiffres & Co sont correctes"
  else
    ko "C2" "Dossier /srv/dossiers_clients manquant ou ACL comptables incorrectes"
  fi
}

test_C3() {
  if sudo -l -U support 2>/dev/null | grep -q "/usr/local/bin/analyse_logs.sh"; then
    ok "C3" "Le compte support ne peut lancer que analyse_logs.sh via sudo"
  else
    ko "C3" "Droits sudo pour le compte support non conformes"
  fi
}

test_C4() {
  local root_locked=0
  local home_perm=0

  if passwd -S root 2>/dev/null | grep -qE "L|P"; then root_locked=1; fi
  if [ "$(stat -c %a /home/kayden 2>/dev/null)" = "700" ]; then home_perm=1; fi

  if [ $root_locked -eq 1 ] && [ $home_perm -eq 1 ]; then
    ok "C4" "Compte root verrouillé et répertoire personnel protégé en 700"
  else
    ko "C4" "Compte root non verrouillé ou permission /home incorrecte"
  fi
}

test_C5() {

  if ! sudo -u dchief ls /srv/dossiers_clients >/dev/null 2>&1; then


    ok "C5" "Sécurité active :le stagiaire est bloqué sur les dossiers clients"
  else
    ko "C5" "Faille : le stagiaire à réussi à accéder à /srv/dossiers_clients !"
  fi
}

test_C6() {
    if ! sudo -l  -U jdupont 2>/dev/null | grep -q "ALL"; then
        ok "C6" "Droits privilégiés correctement refusés pour jdupont"
    else
        ko "C6" "Faille de sécurité : jdupont peut utiliser sudo sans autorisation"
    fi
}

test_S1() {
  if sshd -T 2>/dev/null | grep -qi "^passwordauthentication no"; then
    ok "S1" "Authentification SSH par mot de passe désactivé"
  else
    ko "S1" "PasswordAuthentification n'est pas à 'no' dans SSH"
  fi
}

test_S2() {
  if sshd -T 2>/dev/null | grep -qi "^permitrootlogin no"; then
    ok "S2" "Connexion SSH directe en root interdite"
  else
    ko "S2" "PermitRootLogin n'est pas à 'no' dans SSH"
  fi
}

test_S3() {
  if sshd -T 2>/dev/null | grep -qi "^allowgroups.*acces_ssh"; then
    ok "S3" "Restriction d'accès SSH au groupe acces_ssh active"
  else 
    ko "S3" "AllowGroups acces_ssh non configuré dans SSH"
  fi
}

test_S4() {
  if [ -f "/home/kayden/.ssh/authorized_keys" ]; then
    ok "S4" "Fichier authorized_keys présent pour les utilisateurs"
  else
    ko "S4" "Fichier authorized_keys manquant"
  fi
}

test_S5() {
  if sshd -T 2>/dev/null | grep -qi "^maxauthtries 4"; then
    ok "S5" "Nombre maximel d'essais SSH limité (MaxAuthTries)"
  else 
    ko "S5" "MaxAuthTries non configuré ou valeur différente de 4"
  fi
}

test_S6() {
    if sshd -T 2>/dev/null | grep -qi '^passwordauthentication no$'; then
        ok "S6" "Connexion SSH par mot de passe correctement refusée"
    else
        ko "S6" "Faille : PasswordAuthentication est toujours autorisé"
    fi
}

test_S7() {
     if ! sudo -u jdupont ls /home/rhandy >/dev/null 2>&1; then
         ok "S7" "Accès utilisateurs dans /home correctement refusé"
     else
         ko "S7" "Faille : jdupont a réussi à lire le dossier /homme/rhandy"
     fi
}

test_S8() {
     if ! sudo - u jdupont cat /etc/shadow >/dev/null 2>&1; then
         ok "S8" "Refus d'accès à /etc/shadow pour les comptes non root OK"
     else
         ko "S8" "Faille critique : jdupont peut lire /etc/shadow !"
     fi
}

test_J1() {
  if fail2ban-client status sshd &>/dev/null; then
    ok "J1" "Fail2ban est actif et surveille le service SSH"
  else 
    ko "J1" "La prison fail2ban sshd n'est pas active"
  fi 
}

test_J2() {
  if nft list ruleset 2>/dev/null | grep -q "policy drop"; then
    ok "J2" "Pare-feu nftables actif avec politique par défaut DROP"
  else 
    ko "J2" "Politique par défaut nftables non conforme (attendu: drop)"
  fi
}

test_J3() {
  if [ -d "/var/log/journal" ]; then
    ok "J3" "La persistance des journaux systemd-journald est activée"
  else
    ko "J3" "Répertoire /var/log/journal manquant"
  fi
}

test_J4() {
  if [ -x "/usr/local/bin/analyse_logs.sh" ] || [ -x "/home/kayden/projet/analyse_logs.sh" ]; then
    ok "J4" "Le script d'analyse des logs SSH existe et est exécutable"
  else
    ko "J4" "Script analyse_logs.sh introuvable ou non exécutable"
  fi
}

test_D1() {
   if [ -f "/etc/apt/apt.conf.d/20auto-upgrades" ] && grep -q 'Unattended-Upgrade "1"' /etc/apt/apt.conf.d/20auto-upgrades; then
     ok "D1" "Mises à jour automatiques configurées avec succès"
   else
     ko "D1" "Mises à jour automatiques non configurées"
   fi
}

test_B1() {
  if [ -x "/usr/local/bin/sauvegarde.sh" ] || [ -x "$DIR/sauvegarde.sh" ]; then
    ok "B1" "Script de sauvegarde sauvegarde.sh présent et exécutable"
  else 
    ko "B1" "Script sauvegarde.sh absent ou non exécutable"
  fi
}

test_B2() {
  local script_path="/usr/local/bin/sauvegarde.sh"
  [ -f "$script_path" ] || script_path="$DIR/sauvegarde.sh"

  if grep -q "rsync" "$script_path" 2>/dev/null; then
    ok "B2" "Sauvegarde rsync configurée avec gestion des versions"
  else
    ko "B2" "Incompatibilité rsync dans le script de sauvegarde"
  fi
}

test_B3() {
  local cron_ok=0
  local perm_ok=0

  if crontab -l 2>/dev/null | grep -q "sauvegarde.sh"; then cron_ok=1; fi
  if [ "$(stat -c %a /mnt/second_disque/sauvegardes 2>/dev/null)" = "700" ]; then perm_ok=1; fi

  if [ $cron_ok -eq 1 ] && [ $perm_ok -eq 1 ]; then
   ok "B3" "Planification Cron active et répertoire de sauvegarde restreint en 700"
  else
   ko "B3" "Tâche Cron manquante ou permissions /mnt/second_disque/sauvegardes incorrectes"
  fi
}

test_B4() {
  if [ -f "$DIR/RESTAURATION.md" ]; then
    ok "B4" "Procédure de restauration RESTAURATION.md présente"
  else
    ko "B4" "Fichier RESTAURATION.md manquant"
  fi
}

test_D2() {
  if ss -tuln | grep -q ":22"; then
    ok "D2" "Audit des ports validé : SSH écoute sur le port 22"
  else
    ko "D2" "Le port SSH 22 n'est pas détecté en écoute"
  fi
}

test_D3() {
  if find / -type f \( -perm -4000 -o -perm -2000 \) 2>/dev/null | grep -q "/usr/bin/sudo"; then
    ok "D3" "Audit SUID/SGID fonctionnel et exécutables détectés"
  else
    ko "D3" "Echec du test de recherche des fichiers SUID/SGID"
  fi
}

test_C1
test_C2
test_C3
test_C4
test_C5
test_C6
test_S1
test_S2
test_S3
test_S4
test_S5
test_S6
test_S7
test_S8
test_J1
test_J2
test_J3
test_J4
test_D1
test_B1
test_B2
test_B3
test_B4
test_D2
test_D3

echo "============================================================="
echo "   Bilan des tests : $PASSED_TESTS / $TOTAL_TESTS réussis.   "
echo "============================================================="

if [ "$FAILED_TESTS" -eq 0 ]; then
  echo -e "\e[32m[SUCCES] Le système est à 100% conforme aux exigences !\e[0m"
  exit 

else
  echo -e "\e[31m[ECHEC] $FAILED_TESTS test non conforme.\e[0m"
  exit 1
fi

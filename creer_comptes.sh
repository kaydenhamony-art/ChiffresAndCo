#!/bin/bash
DIR="$(cd "$(dirname "$0")" && pwd)"
while IFS=';' read -r login nom groupe_principal groupes_secondaires; do
    [ "$login" = "login" ] || [ -z "$login" ] || [ -z "$groupe_principal" ] && continue
    if ! getent group "$groupe_principal" >/dev/null; then
        sudo groupadd "$groupe_principal"
    fi
    if ! id "$login" &>/dev/null; then
        sudo useradd -m -g "$groupe_principal" -c "$nom" -s /bin/bash "$login"
        mkdir -p /home/"$login"/.ssh
        touch /home/"$login"/.ssh/authorized_keys
        chown -R "$login":"$groupe_principal" /home/"$login"/.ssh
        chmod 700 /home/"$login"/.ssh
        chmod 600 /home/"$login"/.ssh/authorized.keys
    fi

    if [ -n "$groupes_secondaires" ]; then
        sudo usermod -aG "$groupes_secondaires" "$login"
    fi
done < "$DIR/comptes.csv"

mkdir -p /srv/dossiers_clients
mkdir -p /srv/chiffres_and_co/clients

apt-get install -y acl >/dev/null 2>&1 || true

chown -R root:comptables /srv/dossiers_clients /srv/chiffres_and_co 2>/dev/null || true
chmod -R 770 /srv/dossiers_clients /srv/chiffres_and_co 2>/dev/null || true

for dir in /srv/dossiers_clients /srv/chiffres_and_co/clients; do
  if [ -d "$dir" ]; then
    setfacl -R -m g:comptables:rwx "$dir" 2>/dev/null || true
    setfacl -R -d -m g:comptables:rwx "$dir" 2>/dev/null || true
    setfacl -R -m u:stagiaire:--- "$dir" 2>/dev/null || true
  fi
done


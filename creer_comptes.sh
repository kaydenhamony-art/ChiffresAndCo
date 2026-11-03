#!/bin/bash
DIR="$(cd "$(dirname "$0")" && pwd)"
while IFS=';' read -r login nom groupe_principal groupes_secondaires; do
    [ "$login" = "login" ] || [ -z "$login" ] || [ -z "$groupe_principal" ] && continue
    if ! getent group "$groupe_principal" >/dev/null; then
        sudo groupadd "$groupe_principal"
    fi
    if ! id "$login" &>/dev/null; then
        sudo useradd -m -g "$groupe_principal" -c "$nom" -s /bin/bash "$login"
    fi
    if [ -n "$groupes_secondaires" ]; then
        sudo usermod -aG "$groupes_secondaires" "$login"
    fi
done < "$DIR/comptes.csv"


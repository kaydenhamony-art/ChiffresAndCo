#!/bin/bash

SOURCE_DIRS="/srv /etc"
DEST_DIR="/mnt/second_disque/sauvegardes"
DATE=$(date +%Y-%m-%d_%H-%M-%S)
LOG_FILE="/var/log/chiffres_sauvegarde.log"

if [ "$EUID" -ne 0 ]; then
  echo "[$(date)] Erreur : Ce  script doit être exécuté en tant que root." | tee -a "$LOG_FILE"
  exit 1
fi

mkdir -p "$DEST_DIR"

LATEST_BACKUP=$(ls -dt "$DEST_DIR"/backup_* 2>/dev/null | head -n 1)
CURRENT_DEST="$DEST_DIR/backup_$DATE"

echo "[$(date)] Début de la sauvegarde vers $CURRENT_DEST" | tee -a "$LOG_FILE"

RSYNC_OPTS="-aHAX --delete"
if [ -n "$LATEST_BACKUP" ]; then
  RSYNC_OPTS="$RSYNC_OPTS --link-dest=$LATEST_BACKUP"
fi

rsync $RSYNC_OPTS $SOURCE_DIRS "$CURRENT_DEST" >> "$LOG_FILE" 2>&1

if [ $? -eq 0 ]; then
  echo "[$(date)] Sauvegarde réussie avec succès." | tee -a "$LOG_FILE"
else
  echo "[$(date)] Erreur lors de l'exécution de rsync." | tee -a "$LOG_FILE"
  exit 1
fi

cd /mnt/second_disque/sauvegardes || exit
ls -dt backup_* | tail -n +8 | xargs -I {} rm -rf {}
echo "[$(date)] Rotation effectuée : 7 dernières versions conservées." | tee -a "$LOG_FILE"

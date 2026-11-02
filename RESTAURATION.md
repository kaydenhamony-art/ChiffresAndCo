Pour restaurer des données depuis une sauvegarde en conservant les attributs et ACL (`-aHAX`) :

``` bash
sudo rsync -aHAX /mnt/second_disque/sauvegardes/backup_YYYY-MM-DD_HH-MM-SS/etc/mon_fichier /etc/mon_fichier

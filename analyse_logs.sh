#!/bin/bash

echo "=== Rapport d'analyse des logs SSH ==="
echo "Date de l'analyse : $(date)"
echo "--------------------------------------"

echo -e "\n[+] Dernières connexions et tentatives (Journald) :"
sudo journalctl -u ssh.service --since "24 hours ago" | grep -E "Accepted|Failed" | tail -n 10 

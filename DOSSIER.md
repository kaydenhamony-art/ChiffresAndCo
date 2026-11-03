Dossier Technique Chiffres & Co

Ce dossier technique documente la mise en oeuvre, le déploiement et la sécurisation de l'infrastructure serveur sous Debian 13 pour le cabinet comptable Chiffres & Co

L'architecture répond à un besoin strict de cloisonnement des données et de traçabilité des actions pour 8 utilisateurs répartis en 4 départements :

- Comptables
- Ressources
- Direction
- Stagiaire

Tableau de conformité et références ANSSI

| Exigence du projet        |                                     Réalisation Technique                                     | Test de vérification | Référence ANSSI associée |

| --------------------------|-----------------------------------------------------------------------------------------------|-------------------------------------------------------|-----------------------------------------------------------------------------------------------|----------------------|--------------------------------|-----------------------------------------------------------------------------------------------|------------------------------

| Gestion des utilisateurs  | Automatisation de la création des comptes et groupes via script bash et fichier `comptes.csv` | Vérification de la présence des logins dans `/etc/passwd` et des répertoires `/home/` | ANSSI : Cloisonnement et gestion rigoureuse des privilèges | 

| Cloisonnement des groupes |            Attribution de groupes stricts et de répertoires dédiés dans `/srv/`               | Tests d'accès croisés en lecture/écriture sur les dossiers | ANSSI : restriction des accès aux ressources |

| Dépôt partagé sécurisé    |                     Création de `/srv/commun/depot` avec activation                           | Test d'écriture et de tentative de suppression croisée par les stagiaires | ANSSI : Contrôle d'intégrité e des flux partagés |

| Sécurisation des services |              Durcissement SSH, pare feu `nftables` et protection `fail2ban`                   | Audit automatique des configurations de services et règles de filtrage réseau | ANSSI : Durcissement des services exposés |

Choix Techniques et justifications :

Parsing rigoureux du fichier CSV
Option retenue : Utilisation d'u séparateur virgule strict dans le script `creer_comptes.sh`
Justification : Garantit la robustesse du traitement automatisé et évite les erreurs d'interprétation des champs lors de la création en masse

Centralisation des données dans `/srv/` 
Option retenue : Implantation des dossiers conformément au standard FHS
Justification : Sépare les données applicatives et des répertoires personnels `/home/`facilitant les sauvegardes globales et l'application des permissions

Isolation des stagiaires
Option retenue : Droits restreints  et accès axclusif en écriture seule sur le dépôt partagé
Justification : Application stricte du principe du moindre privilège pour empêcher tout accès non autorisé aux documents sensibles des autres départements

Analyse de défense et matrice de sécurité:

Vecteurs d'attaques atténués 
Force brute SSH : Neutralisée par `fail2ban`et la désactivation totale de l'accès direct `root`
Elevation de privilèges horizontale : Empêchée par le cloisonnement des groupes sur les répertoires `/srv/`
Compte stagiaire compromis : Empêche la suppression ou la modification des fichiers d'autrui sur le dépôt partagé

Limites inhérentes
Exfiltration légitime: Un utilisateur disposant de droits en lecture peut copier des données vers l'extérieur 
Vulnérabilités applicatives : Le durcissement porte sur l'OS et ne couvre pas les failles zero day logicielles non auditées

Procédure opérationnelle de restauration:

En cas d'incident ou de corruption de données la restauration s'effectue comme ça :

Localiser l'archive de sauvegarde valide 
```bash
ls -lh /var/backups/

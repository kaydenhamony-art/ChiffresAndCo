Chiffres & Co, Automatisation et Administration Système

Scripts Bash d'administration système sous Debian pour la gestion automatisée des accès, des répertoires, des sauvegardes et de l'analyse de logs du cabinet comptable Chiffres & Co.

Fonctionnalités
- Gestion des utilisateurs et groupes : création automatisée des comptes (`Comptables`, `RH`, `Direction`, `Stagiaire`) à partir d'un fichier CSV.
- Sécurisation des accès : attribution des permissions et cloisonnement des répertoires par service.
- Maintenance et suivi : scripts de sauvegarde, de vérification d'intégrité et d'analyse des logs système.

Prérequis
- Système d'exploitation Debian 13
- Compte disposant des privilèges `root` (ou `sudo`)
- `git` installé

Installation et utilisation

```bash
git clone [https://github.com/kaydenhamony-art/ChiffresAndCo.git](https://github.com/kaydenhamony-art/ChiffresAndCo.git)
cd ChiffresAndCo
chmod +x *.sh
sudo ./installer.sh
sudo ./creer_comptes.sh

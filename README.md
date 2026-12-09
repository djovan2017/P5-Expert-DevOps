# Projet 5 – Expert DevOps

## 1. Présentation du projet

Ce dépôt contient les réalisations du projet 5 de la formation Expert DevOps d'OpenClassrooms.

Ce projet a pour objectif de mettre en pratique plusieurs compétences fondamentales du DevOps :

- Infrastructure as Code (IaC).
- Automatisation du provisionnement cloud.
- Gestion de configuration.
- Automatisation du déploiement applicatif.
- Conteneurisation.
- Monitoring et logging.
- Répartition de charge et résilience applicative.
- Indexation, analyse et visualisation des données.
- Sécurisation des accès aux infrastructures.
- Gestion du cycle de vie des infrastructures.
- Maîtrise de la consommation des ressources cloud.

### Synthèse des réalisations

| Réalisation | Technologies principales | Statut |
|---|---|---|
| Exercice 1 – Déploiement applicatif sur AWS | Terraform, Ansible, EC2, Nginx, Angular | Terminé |
| Exercice 2 – Monitoring et logging local | Docker Compose, Elasticsearch, Kibana | Terminé |
| Exercice 2 – Monitoring et logging sur AWS | Terraform, Ansible, EC2, Docker Compose, OpenSearch, Python | Terminé |
| Exercice 3 – Load Balancer HAProxy sur AWS | Terraform, EC2, Docker, HAProxy | Tests initiaux validés ; accès simplifiés, vérifications finales en cours |

La réalisation AWS de l'exercice 2 constitue un approfondissement complémentaire permettant de réutiliser les pratiques d'automatisation mises en œuvre dans l'exercice 1.

## 2. Organisation du projet

Le projet est organisé par exercice et par environnement de déploiement.

```text
Projet_5/
├── Exercice_1/
│   ├── README.md
│   └── aws/
│       ├── terraform/
│       │   ├── .terraform.lock.hcl
│       │   ├── main.tf
│       │   ├── variables.tf
│       │   ├── outputs.tf
│       │   └── terraform.tfvars.example
│       └── ansible/
│           ├── hosts
│           ├── deploy.yml
│           ├── files/
│           │   └── nginx.conf
│           └── app/
│               └── olympic-games-starter/
├── Exercice_2/
│   ├── README.md
│   ├── docker/
│   │   ├── README.md
│   │   ├── docker-compose.yml
│   │   └── kibana/
│   │       └── dashboard-nginx.ndjson
│   └── aws/
│       ├── README.md
│       ├── terraform/
│       │   ├── .terraform.lock.hcl
│       │   ├── main.tf
│       │   ├── variables.tf
│       │   ├── outputs.tf
│       │   └── terraform.tfvars.example
│       ├── ansible/
│       │   ├── hosts
│       │   ├── deploy.yml
│       │   └── files/
│       │       └── docker-compose.yml
│       ├── opensearch/
│       │   ├── dashboard-nginx.ndjson
│       │   └── nginx-access-mapping.json
│       ├── scripts/
│       │   └── import_nginx_logs.py
│       └── samples/
│           └── nginx-access.log
├── Exercice_3/
│   ├── README.md
│   └── aws/
│       ├── README.md
│       ├── main.tf
│       ├── install-webserver.sh
│       ├── haproxy.cfg
│       ├── terraform.tfvars.example
│       └── .terraform.lock.hcl
├── preuves/
│   ├── exercice_1/
│   ├── exercice_2/
│   │   └── aws/
│   └── exercice_3/
├── .gitignore
└── README.md
```

Le dossier `preuves/` est conservé localement et exclu du dépôt Git.

Le fichier source `nginx-access.log` est également destiné à rester local. Sa procédure de téléchargement est disponible dans la documentation AWS de l'exercice 2.

## 3. Exercice 1 – Automatisation du provisionnement et du déploiement

### 3.1. Objectif

Automatiser le provisionnement d'une infrastructure AWS et le déploiement d'une application Angular à l'aide de Terraform et d'Ansible.

### 3.2. Technologies utilisées

- AWS EC2.
- Terraform.
- Ansible.
- Ubuntu.
- Nginx.
- Angular.

### 3.3. Architecture

```text
Terraform
    |
    v
Infrastructure AWS
    |
    v
Instance EC2 — Ubuntu
    ^
    |
Ansible
    |
    v
Nginx + Application Angular
    ^
    |
Navigateur HTTP
```

### 3.4. Réalisations

- Provisionnement automatisé d'une instance EC2 de type `t3.micro`.
- Configuration des règles de sécurité AWS.
- Configuration de l'accès SSH.
- Installation et configuration de Nginx.
- Déploiement automatique de l'application Angular.
- Vérification de l'accessibilité HTTP.
- Validation de l'idempotence Ansible.
- Destruction complète des ressources provisionnées.

### 3.5. Résultats

| Indicateur | Résultat |
|---|---|
| Ressources AWS provisionnées | 7 |
| Connectivité Ansible | Validée |
| Réponse HTTP | 200 OK |
| Modifications lors du deuxième déploiement Ansible | 0 |
| Ressources AWS détruites | 7 |
| Ressources restantes dans l'état Terraform | 0 |

L'infrastructure AWS a été détruite après les tests afin de préserver les crédits disponibles.

### 3.6. Documentation

[Consulter la documentation complète de l'exercice 1](Exercice_1/README.md)

## 4. Exercice 2 – Monitoring et logging avec la stack ELK

### 4.1. Objectif

Mettre en place une solution permettant d'indexer, d'explorer et de visualiser des journaux d'accès Nginx.

Deux implémentations ont été réalisées :

- Une implémentation locale avec Elasticsearch et Kibana.
- Une implémentation cloud complémentaire avec OpenSearch et OpenSearch Dashboards sur AWS EC2.

### 4.2. Environnement Docker local

La solution locale repose sur Docker Compose, Elasticsearch et Kibana.

#### Architecture

```text
Journaux Nginx
      |
      v
Importation depuis Kibana
      |
      v
Elasticsearch
      |
      v
Kibana
      |
      v
Dashboard de monitoring
```

#### Réalisations

- Déploiement d'Elasticsearch et de Kibana.
- Importation des journaux Nginx.
- Création de l'index `nginx-access`.
- Exploration des données avec Discover.
- Création de trois visualisations.
- Création d'un tableau de bord de monitoring.
- Exportation des objets Kibana au format NDJSON.
- Conservation des données dans un volume Docker persistant.
- Récupération du dashboard après redémarrage des conteneurs.

#### Résultats

| Indicateur | Résultat |
|---|---|
| Documents indexés | 14 496 |
| Index Elasticsearch | nginx-access |
| Visualisations réalisées | 3 |
| Tableau de bord | Monitoring et logging - Nginx |
| Export Kibana | dashboard-nginx.ndjson |
| Persistance des données après redémarrage | Validée |

### 4.3. Environnement AWS – OpenSearch

Cette réalisation complémentaire reprend la démarche d'automatisation utilisée dans l'exercice 1.

OpenSearch et OpenSearch Dashboards sont déployés sur une instance Amazon EC2 à l'aide de Terraform, Ansible et Docker Compose.

Il s'agit d'une installation autogérée d'OpenSearch, et non du service managé Amazon OpenSearch Service.

#### Architecture

```text
Poste de travail local
│
├── Terraform
│   └── Provisionnement AWS
│
├── Ansible
│   └── Configuration distante
│
├── Python
│   └── Importation des logs via API Bulk
│
└── Navigateur
    └── Accès via tunnel SSH
AWS — eu-north-1 (Stockholm)
│
└── Instance EC2 — m7i-flex.large
    │
    ├── Ubuntu 24.04 LTS
    │
    ├── Docker Compose
    │   ├── OpenSearch
    │   └── OpenSearch Dashboards
    │
    └── Stockage EBS chiffré
        └── Volume Docker persistant
```

#### Infrastructure

| Caractéristique | Configuration |
|---|---|
| Région AWS | eu-north-1 — Stockholm |
| Instance EC2 | m7i-flex.large |
| Processeurs virtuels | 2 vCPU |
| Mémoire vive | 8 Gio |
| Stockage | EBS gp3 de 20 Go |
| Système d'exploitation | Ubuntu 24.04 LTS |
| Accès distant | SSH |
| Chiffrement du disque | Activé |
| IMDSv2 | Obligatoire |

Le choix d'une instance disposant de davantage de mémoire que celle de l'exercice 1 répond aux besoins d'OpenSearch et d'OpenSearch Dashboards.

#### Réalisations

- Provisionnement automatisé de l'infrastructure AWS avec Terraform.
- Configuration du serveur avec Ansible.
- Installation de Docker et Docker Compose.
- Déploiement d'OpenSearch et d'OpenSearch Dashboards.
- Vérification de l'idempotence Ansible.
- Configuration des accès via des tunnels SSH.
- Création d'un mapping OpenSearch personnalisé.
- Développement d'un script Python d'importation des logs.
- Importation des documents via l'API Bulk.
- Exploration des données avec Discover.
- Création des trois visualisations demandées.
- Création du tableau de bord.
- Vérification de la persistance des données après arrêt et redémarrage de l'instance EC2.
- Exportation des objets sauvegardés au format NDJSON.
- Destruction complète des ressources provisionnées.

#### Résultats

| Indicateur | Résultat |
|---|---|
| Ressources AWS provisionnées | 5 |
| Connectivité Ansible | Validée |
| Modifications lors du premier déploiement Ansible | 5 |
| Modifications lors du deuxième déploiement Ansible | 0 |
| Conteneurs déployés | 2 |
| Documents indexés | 14 496 |
| Index OpenSearch | nginx-access |
| Visualisations réalisées | 3 |
| Tableau de bord | Monitoring et logging - Nginx |
| Persistance après redémarrage EC2 | Validée |
| Objets sauvegardés exportés | 5 |
| Références manquantes dans l'export | 0 |
| Ressources AWS détruites | 5 |
| Ressources restantes dans l'état Terraform | 0 |

### 4.4. Visualisations réalisées

Les trois visualisations demandées ont été réalisées dans les deux environnements.

| Visualisation | Description |
|---|---|
| Donut | Répartition des verbes HTTP |
| Histogramme | Volume de données envoyées par tranche de 12 heures |
| Histogramme empilé | Top 5 des requêtes HTTP par tranche de 12 heures |

Les visualisations sont regroupées dans un tableau de bord nommé :

**Monitoring et logging - Nginx**

La période d'analyse couvre les journaux historiques du 24 juin au 21 août 2024.

Les requêtes GET représentent environ 89,70 % du trafic observé, suivies des requêtes HEAD avec environ 9,98 %.

Les histogrammes ont été contrôlés afin de vérifier l'utilisation effective d'un intervalle de 12 heures pour la période analysée.

Dans OpenSearch Dashboards, cet intervalle peut évoluer automatiquement selon la période sélectionnée et les conditions d'affichage.

### 4.5. Comparaison des deux environnements

| Critère | Docker local | AWS EC2 |
|---|---|---|
| Hébergement | Poste de travail local | Cloud AWS |
| Moteur d'indexation | Elasticsearch | OpenSearch |
| Interface de visualisation | Kibana | OpenSearch Dashboards |
| Provisionnement | Environnement local existant | Terraform |
| Gestion de configuration | Docker Compose | Ansible et Docker Compose |
| Importation des logs | Interface Kibana | Python et API Bulk |
| Documents indexés | 14 496 | 14 496 |
| Visualisations | 3 | 3 |
| Accès au dashboard | localhost:5601 | localhost:5602 via SSH |
| Stockage persistant | Volume Docker local | Volume Docker sur EBS |
| Export | NDJSON | NDJSON |
| État de l'environnement | Conservé localement | Infrastructure détruite |

### 4.6. Documentation

- [Présentation générale de l'exercice 2](Exercice_2/README.md)
- [Documentation technique de l'environnement Docker](Exercice_2/docker/README.md)
- [Documentation technique de l'environnement AWS/OpenSearch](Exercice_2/aws/README.md)

## 5. Exercice 3 – Load Balancer HAProxy sur AWS

### 5.1. Objectif et architecture

Mettre en place un répartiteur de charge HTTP devant deux instances de la même application web, en utilisant le mode AWS du starter-kit.

```mermaid
flowchart LR
    Client[Navigateur] -->|HTTP 80| LB[HAProxy - EC2]
    LB -->|HTTP 80| W0[Webserver 0 - EC2]
    LB -->|HTTP 80| W1[Webserver 1 - EC2]
```

Trois instances t3.micro sous Ubuntu 24.04 LTS ont été déployées dans la région eu-north-1. Les deux serveurs applicatifs exécutent nginxdemos/hello dans Docker. HAProxy communique avec eux via leurs IP privées.

### 5.2. Réalisations

- Adaptation du starter-kit Terraform : région, AMI, profil `p5-devops` intégré au provider et restriction SSH au poste local et à la plage EC2 Instance Connect de Stockholm.
- Réutilisation de la paire de clés `~/.ssh/p5_aws_ed25519`, sans génération de clé privée par Terraform ni export manuel de variables AWS.
- Connexion directe aux instances depuis la console AWS avec EC2 Instance Connect, utilisateur `ubuntu`.
- Adaptation du script Bash : politique Docker `--restart unless-stopped`, sans ajout d'Ansible.
- Configuration du frontend HTTP sur le port 80 et du backend Round Robin.
- Contrôles HTTP GET / avec code attendu 200, intervalle 2 s, timeout de contrôle 2 s, fall 3 et rise 2.
- Arrêt manuel puis redémarrage du conteneur du serveur 0.
- Vérification de la continuité après détection et de la réintégration automatique.
- Récupération du fichier haproxy.cfg et comparaison des empreintes SHA-256.
- Destruction des sept ressources Terraform initiales.
- Redéploiement avec la configuration simplifiée à cinq ressources et récupération du livrable actualisé.

### 5.3. Résultats

Les résultats chiffrés ci-dessous correspondent au déploiement initial.

| Test | Résultat observé |
|---|---|
| Round Robin initial | 10 réponses, 5 par serveur |
| Contrôles HTTP | Deux serveurs UP, L7OK, HTTP 200 |
| Panne applicative | Serveur 0 DOWN, L4CON ; serveur 1 UP |
| Continuité après détection | 9 réponses réussies du serveur 1, test interrompu manuellement |
| Rétablissement | Deux serveurs UP sans redémarrage de HAProxy |
| Round Robin après rétablissement | 10 réponses, 5 par serveur |
| Intégrité du livrable | Empreintes locale et distante identiques |
| Ressources Terraform détruites (déploiement initial) | 7 |

Le champ Server name distingue les deux applications ; leur adresse Docker interne peut être identique sur des hôtes distincts. Les tests ne garantissent pas une absence d'erreurs pendant la détection de la panne.

### 5.4. Documentation et livrable

- [Présentation de l'exercice 3](Exercice_3/README.md)
- [Guide technique AWS](Exercice_3/aws/README.md)
- [Livrable HAProxy](Exercice_3/aws/haproxy.cfg)

Les IP privées du livrable doivent être actualisées manuellement lors d'un nouveau provisionnement. La configuration simplifiée a été déployée le 9 décembre 2026. La connexion navigateur et la reprise des applications après arrêt/redémarrage des Webservers ont été confirmées selon le retour de test. Les IP publiques peuvent changer lors de ce redémarrage ; les IP privées principales sont conservées. Le fichier HAProxy a été récupéré avec la clé habituelle. La nouvelle comparaison SHA-256 a confirmé l’intégrité du livrable actualisé. La destruction du nouvel environnement a été réalisée avec succès : cinq ressources supprimées. Aucun nouveau test de panne chiffré n'a été documenté.

## 6. Technologies et versions

| Technologie | Version utilisée |
|---|---|
| Ubuntu | 24.04 LTS |
| Terraform | 1.17.2 |
| AWS CLI | 2.41.0 |
| Ansible Core | 2.16.3 |
| Nginx | 1.24.0 |
| Docker sur le poste local | 29.8.0 |
| Docker Compose sur le poste local | 5.5.1 |
| Docker sur EC2 – Exercice 2 | Installation via APT |
| Docker Compose sur EC2 – Exercice 2 | Version 2 |
| Elasticsearch | 7.14.0 |
| Kibana | 7.14.0 |
| OpenSearch | 2.19.4 |
| OpenSearch Dashboards | 2.19.4 |
| Python | 3.12.3 |
| HAProxy – Exercice 3 | 2.8.30 |
| Nginx – Exercice 3 | 1.29.1 (image de démonstration observée) |

## 7. Compétences DevOps mobilisées

| Domaine | Mise en pratique |
|---|---|
| Infrastructure as Code | Provisionnement AWS avec Terraform |
| Gestion de configuration | Automatisation avec Ansible |
| Déploiement applicatif | Installation de Nginx et déploiement Angular |
| Conteneurisation | Docker |
| Orchestration de conteneurs | Docker Compose |
| Logging | Importation et indexation des journaux Nginx |
| Traitement des données | Expressions régulières et Python |
| Intégration API | Utilisation de l'API Bulk OpenSearch |
| Visualisation | Kibana et OpenSearch Dashboards |
| Sécurité | SSH, EC2 Instance Connect, groupes de sécurité AWS, chiffrement EBS |
| Idempotence | Exécutions successives des playbooks Ansible |
| Persistance | Volumes Docker, stockage EBS et redémarrage automatique des applications de l’exercice 3 |
| Gestion des coûts | Arrêt et destruction des ressources cloud |
| Gestion de versions | Git et GitHub |
| Documentation | README et procédures techniques |
| Load Balancing | HAProxy et Round Robin |
| Résilience applicative | Health Checks HTTP, exclusion et réintégration automatiques |

## 8. Sécurité

Plusieurs mesures de sécurité ont été appliquées au cours de la réalisation du projet :

- Restriction des accès SSH.
- Authentification par clé SSH.
- Utilisation d'un profil AWS CLI dédié.
- Exercice 3 : profil intégré au provider Terraform, réutilisation de la clé SSH habituelle et accès navigateur EC2 Instance Connect limité à la plage régionale autorisée.
- Exclusion des identifiants et fichiers sensibles du dépôt Git.
- Exposition locale des services Elasticsearch et Kibana.
- Exposition locale des services OpenSearch et OpenSearch Dashboards sur EC2.
- Accès distant aux services OpenSearch via des tunnels SSH.
- Chiffrement du disque EBS de l'exercice 2.
- Utilisation obligatoire d'IMDSv2 pour l'instance EC2 de l'exercice 2.
- Destruction des ressources AWS après utilisation.
- Communications HAProxy vers les backends via les IP privées et protection des fichiers d’état de l’exercice 3.

Le fichier `.gitignore` permet notamment d'exclure les fichiers d'état Terraform, les fichiers de variables sensibles, les clés privées et les captures d'écran.

Les journaux Nginx bruts sont destinés à être exclus du dépôt Git, car ils contiennent notamment des adresses IP de clients.

Les environnements réalisés sont destinés à un usage pédagogique et ne constituent pas des configurations de production.

Les mécanismes de sécurité applicative d'Elasticsearch et d'OpenSearch sont désactivés dans les environnements de formation utilisés.

## 9. Gestion du cycle de vie et des coûts AWS

Les trois réalisations AWS ont été effectuées en conservant le compte sur son plan gratuit, sans passage volontaire au plan payant.

Les ressources ont été provisionnées uniquement pour les besoins des déploiements et des tests.

### Bilan des ressources Terraform

| Infrastructure | Ressources créées | Ressources détruites | Ressources restantes dans le state |
|---|---:|---:|---:|
| Exercice 1 – Angular | 7 | 7 | 0 |
| Exercice 2 – OpenSearch | 5 | 5 | 0 |
| Exercice 3 – HAProxy | 7 | 7 | 0 |
| Total des déploiements initiaux | 19 | 19 | 0 |

Ce bilan exclut les reprovisionnements de démonstration.

Les trois infrastructures AWS initiales ont été détruites après validation de leur fonctionnement. La configuration simplifiée de l’exercice 3 comporte désormais cinq ressources (trois EC2, un groupe de sécurité et une paire de clés AWS). Le plan de migration indiquait 4 créations, 1 modification et 6 suppressions. Ce redéploiement est exclu du bilan historique ci-dessus ; sa destruction a été confirmée par Terraform. La clé SSH locale habituelle doit être conservée.

Pour l'exercice 2, la résiliation de l'instance EC2 et la suppression du volume EBS ont également été vérifiées dans la console AWS.

Les ressources AWS par défaut ont été conservées.

L'éligibilité des instances au Free Tier ne garantit pas une absence de consommation des crédits AWS.

Le coût définitif des expérimentations n'a pas été établi.

## 10. Livrables

### 10.1. Exercice 1

| Livrable | Emplacement |
|---|---|
| Configuration Terraform | `Exercice_1/aws/terraform/` |
| Configuration Ansible | `Exercice_1/aws/ansible/` |
| Documentation technique | `Exercice_1/README.md` |
| Captures d'écran | `preuves/exercice_1/` |

### 10.2. Exercice 2 – Docker

| Livrable | Emplacement |
|---|---|
| Documentation générale | `Exercice_2/README.md` |
| Configuration Docker Compose | `Exercice_2/docker/docker-compose.yml` |
| Documentation Docker | `Exercice_2/docker/README.md` |
| Export du tableau de bord Kibana | `Exercice_2/docker/kibana/dashboard-nginx.ndjson` |
| Captures d'écran | `preuves/exercice_2/` |

### 10.3. Exercice 2 – AWS

| Livrable | Emplacement |
|---|---|
| Configuration Terraform | `Exercice_2/aws/terraform/` |
| Configuration Ansible | `Exercice_2/aws/ansible/` |
| Configuration Docker Compose | `Exercice_2/aws/ansible/files/docker-compose.yml` |
| Script Python d'importation | `Exercice_2/aws/scripts/import_nginx_logs.py` |
| Mapping OpenSearch | `Exercice_2/aws/opensearch/nginx-access-mapping.json` |
| Export du tableau de bord | `Exercice_2/aws/opensearch/dashboard-nginx.ndjson` |
| Documentation AWS | `Exercice_2/aws/README.md` |
| Captures complémentaires | `preuves/exercice_2/aws/` |

### 10.4. Exercice 3 – AWS

| Livrable | Emplacement |
|---|---|
| Configuration HAProxy (livrable principal) | `Exercice_3/aws/haproxy.cfg` |
| Configuration Terraform | `Exercice_3/aws/main.tf` |
| Script d'installation | `Exercice_3/aws/install-webserver.sh` |
| Documentation générale | `Exercice_3/README.md` |
| Documentation AWS | `Exercice_3/aws/README.md` |
| Captures complémentaires (inventaire à vérifier) | `preuves/exercice_3/` |

Les captures d'écran sont conservées séparément du dépôt Git pour la présentation et l'évaluation du projet.

Les exports NDJSON contiennent les objets de visualisation, mais pas les journaux Nginx indexés.

## 11. État d'avancement

| Réalisation | Statut |
|---|---|
| Exercice 1 – Infrastructure AWS | Terminé |
| Exercice 1 – Déploiement Ansible | Terminé |
| Exercice 1 – Application Angular accessible | Validé |
| Exercice 1 – Test d'idempotence | Validé |
| Exercice 1 – Destruction des ressources | Validée |
| Exercice 2 – Environnement Docker | Terminé |
| Exercice 2 – Importation des logs dans Elasticsearch | Terminée |
| Exercice 2 – Visualisations Kibana | Terminées |
| Exercice 2 – Tableau de bord Kibana | Terminé |
| Exercice 2 – Export Kibana | Réalisé |
| Exercice 2 – Infrastructure AWS | Terminé |
| Exercice 2 – Déploiement Ansible | Terminé |
| Exercice 2 – Test d'idempotence Ansible | Validé |
| Exercice 2 – Déploiement OpenSearch | Terminé |
| Exercice 2 – Importation des logs dans OpenSearch | Terminée |
| Exercice 2 – Visualisations OpenSearch | Terminées |
| Exercice 2 – Tableau de bord OpenSearch | Terminé |
| Exercice 2 – Test de persistance AWS | Validé |
| Exercice 2 – Export OpenSearch Dashboards | Réalisé |
| Exercice 2 – Destruction des ressources AWS | Validée |
| Exercice 3 – Provisionnement et configuration HAProxy | Terminé |
| Exercice 3 – Round Robin et Health Checks | Validés |
| Exercice 3 – Continuité après détection et réintégration | Validées |
| Exercice 3 – Intégrité du livrable et destruction AWS initiales | Validées |
| Exercice 3 – Simplification AWS et SSH, redéploiement | Réalisés |
| Exercice 3 – EC2 Instance Connect et reprise automatique | Confirmés selon les retours de test |
| Exercice 3 – Intégrité du livrable actualisé | Validée |
| Exercice 3 – Destruction du nouvel environnement | Validée : 5 ressources détruites |
| Exercice 3 – Publication GitHub | Version initiale publiée ; corrections à publier |
| Documentation technique | Rédigée |

Ces statuts correspondent aux réalisations et validations techniques effectuées pendant le projet. Ils ne constituent pas une validation pédagogique officielle.

## 12. Limites et perspectives d'amélioration

Les solutions mises en œuvre sont adaptées à un environnement pédagogique.

Les principales limites identifiées sont :

- Utilisation d'architectures à nœud unique.
- Absence de haute disponibilité complète : HAProxy reste un point unique de défaillance et les trois instances de l’exercice 3 partagent une zone de disponibilité.
- Exercice 3 : HTTP non chiffré, backends directement accessibles sur le port 80, absence de tests de charge et de mesure des délais de basculement.
- Exercice 3 : plusieurs réglages de Health Checks non comparés expérimentalement, configuration HAProxy manuelle après nouveau provisionnement et absence de nouveau test de panne chiffré après simplification.
- Sécurité applicative désactivée pour Elasticsearch et OpenSearch.
- Importation ponctuelle de journaux historiques.
- Absence de collecte continue des logs.
- Absence de service Logstash dédié.
- Absence de supervision complète des métriques système et de tracing distribué.
- Intervalle temporel des histogrammes OpenSearch dépendant des conditions d'affichage.
- Absence de test de redéploiement complet de l'exercice 1 depuis la nouvelle arborescence.
- Absence de test de recréation complète de l'environnement Docker local à partir du fichier Compose reconstitué.
- Absence de test de restauration complète des dashboards dans de nouveaux environnements.

Des améliorations pourraient être envisagées dans un contexte de production :

- Mise en place de clusters distribués.
- Redondance HAProxy, architecture multi-AZ et tests de charge.
- Activation de l'authentification applicative.
- Chiffrement TLS.
- Gestion centralisée des secrets.
- Collecte continue des journaux.
- Configuration d'alertes.
- Mise en place de sauvegardes régulières.
- Supervision des métriques système.
- Intégration dans une chaîne CI/CD.

## 13. Ressources pédagogiques et documentaires

Les fichiers de départ, l'application Angular et les journaux Nginx sont fournis par OpenClassrooms.

- [Starter-kit du projet](https://github.com/OpenClassrooms-Student-Center/DevOps-4091)
- [Documentation Terraform](https://developer.hashicorp.com/terraform/docs)
- [Documentation Ansible](https://docs.ansible.com/)
- [Documentation AWS](https://docs.aws.amazon.com/)
- [Documentation Docker](https://docs.docker.com/)
- [Documentation Elastic](https://www.elastic.co/guide/)
- [Documentation OpenSearch](https://docs.opensearch.org/)
- [Documentation Python](https://docs.python.org/3/)
- [Documentation HAProxy](https://docs.haproxy.org/2.8/configuration.html)
- [Health Checks HAProxy](https://www.haproxy.com/documentation/haproxy-configuration-tutorials/service-reliability/health-checks/)
- [Image nginxdemos/hello](https://hub.docker.com/r/nginxdemos/hello/)

## 14. Conclusion

Ce projet permet de mettre en pratique une démarche DevOps associant automatisation des infrastructures, gestion de configuration, déploiement applicatif, conteneurisation et observabilité.

L'exercice 1 a permis d'automatiser le provisionnement d'une infrastructure AWS et le déploiement d'une application Angular avec Terraform et Ansible.

L'exercice 2 a permis de mettre en œuvre deux solutions d'indexation, d'analyse et de visualisation des journaux Nginx :

- Une solution locale avec Elasticsearch et Kibana.
- Une solution cloud complémentaire avec OpenSearch et OpenSearch Dashboards sur AWS EC2.

La réalisation AWS de l'exercice 2 illustre la réutilisation des compétences acquises dans l'exercice 1 pour répondre à un nouveau besoin technique.

L’exercice 3 a démontré la répartition Round Robin, la détection d’une panne applicative, la continuité après détection et la réintégration automatique avec HAProxy sur AWS.

La simplification de l’exercice 3 a permis de réutiliser la clé SSH habituelle, de supprimer les exports manuels, de se connecter depuis la console AWS et de permettre la reprise automatique des conteneurs Docker, sans modifier l’architecture à trois instances.

Les tests d'idempotence, de persistance des données et de destruction des infrastructures initiales complètent les validations fonctionnelles. Les dernières vérifications du nouvel environnement HAProxy restent à terminer.

La documentation et l'organisation du dépôt facilitent la compréhension, la maintenance et la reproduction des différentes réalisations.

---

**Projet 5 — Expert DevOps**

Formation OpenClassrooms

Infrastructure as Code | Automatisation | Conteneurisation | Monitoring | Logging | Load Balancing | AWS
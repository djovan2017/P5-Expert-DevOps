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
├── preuves/
│   ├── exercice_1/
│   └── exercice_2/
│       └── aws/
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

## 5. Technologies et versions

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

## 6. Compétences DevOps mobilisées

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
| Sécurité | SSH, groupes de sécurité AWS, chiffrement EBS |
| Idempotence | Exécutions successives des playbooks Ansible |
| Persistance | Volumes Docker et stockage EBS |
| Gestion des coûts | Arrêt et destruction des ressources cloud |
| Gestion de versions | Git et GitHub |
| Documentation | README et procédures techniques |

## 7. Sécurité

Plusieurs mesures de sécurité ont été appliquées au cours de la réalisation du projet :

- Restriction des accès SSH.
- Authentification par clé SSH.
- Utilisation d'un profil AWS CLI dédié.
- Exclusion des identifiants et fichiers sensibles du dépôt Git.
- Exposition locale des services Elasticsearch et Kibana.
- Exposition locale des services OpenSearch et OpenSearch Dashboards sur EC2.
- Accès distant aux services OpenSearch via des tunnels SSH.
- Chiffrement du disque EBS de l'exercice 2.
- Utilisation obligatoire d'IMDSv2 pour l'instance EC2 de l'exercice 2.
- Destruction des ressources AWS après utilisation.

Le fichier `.gitignore` permet notamment d'exclure les fichiers d'état Terraform, les fichiers de variables sensibles, les clés privées et les captures d'écran.

Les journaux Nginx bruts sont destinés à être exclus du dépôt Git, car ils contiennent notamment des adresses IP de clients.

Les environnements réalisés sont destinés à un usage pédagogique et ne constituent pas des configurations de production.

Les mécanismes de sécurité applicative d'Elasticsearch et d'OpenSearch sont désactivés dans les environnements de formation utilisés.

## 8. Gestion du cycle de vie et des coûts AWS

Les deux exercices AWS ont été réalisés en conservant le compte sur son plan gratuit, sans passage volontaire au plan payant.

Les ressources ont été provisionnées uniquement pour les besoins des déploiements et des tests.

### Bilan des ressources Terraform

| Infrastructure | Ressources créées | Ressources détruites | Ressources restantes dans le state |
|---|---:|---:|---:|
| Exercice 1 – Angular | 7 | 7 | 0 |
| Exercice 2 – OpenSearch | 5 | 5 | 0 |
| Total | 12 | 12 | 0 |

Les deux infrastructures AWS ont été détruites après validation de leur fonctionnement.

Pour l'exercice 2, la résiliation de l'instance EC2 et la suppression du volume EBS ont également été vérifiées dans la console AWS.

Les ressources AWS par défaut ont été conservées.

L'éligibilité des instances au Free Tier ne garantit pas une absence de consommation des crédits AWS.

Le coût définitif des expérimentations n'a pas été établi.

## 9. Livrables

### 9.1. Exercice 1

| Livrable | Emplacement |
|---|---|
| Configuration Terraform | `Exercice_1/aws/terraform/` |
| Configuration Ansible | `Exercice_1/aws/ansible/` |
| Documentation technique | `Exercice_1/README.md` |
| Captures d'écran | `preuves/exercice_1/` |

### 9.2. Exercice 2 – Docker

| Livrable | Emplacement |
|---|---|
| Documentation générale | `Exercice_2/README.md` |
| Configuration Docker Compose | `Exercice_2/docker/docker-compose.yml` |
| Documentation Docker | `Exercice_2/docker/README.md` |
| Export du tableau de bord Kibana | `Exercice_2/docker/kibana/dashboard-nginx.ndjson` |
| Captures d'écran | `preuves/exercice_2/` |

### 9.3. Exercice 2 – AWS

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

Les captures d'écran sont conservées séparément du dépôt Git pour la présentation et l'évaluation du projet.

Les exports NDJSON contiennent les objets de visualisation, mais pas les journaux Nginx indexés.

## 10. État d'avancement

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
| Documentation technique | Rédigée |

Ces statuts correspondent aux réalisations et validations techniques effectuées pendant le projet. Ils ne constituent pas une validation pédagogique officielle.

## 11. Limites et perspectives d'amélioration

Les solutions mises en œuvre sont adaptées à un environnement pédagogique.

Les principales limites identifiées sont :

- Utilisation d'architectures à nœud unique.
- Absence de haute disponibilité.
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
- Activation de l'authentification applicative.
- Chiffrement TLS.
- Gestion centralisée des secrets.
- Collecte continue des journaux.
- Configuration d'alertes.
- Mise en place de sauvegardes régulières.
- Supervision des métriques système.
- Intégration dans une chaîne CI/CD.

## 12. Ressources pédagogiques et documentaires

Les fichiers de départ, l'application Angular et les journaux Nginx sont fournis par OpenClassrooms.

- [Starter-kit du projet](https://github.com/OpenClassrooms-Student-Center/DevOps-4091)
- [Documentation Terraform](https://developer.hashicorp.com/terraform/docs)
- [Documentation Ansible](https://docs.ansible.com/)
- [Documentation AWS](https://docs.aws.amazon.com/)
- [Documentation Docker](https://docs.docker.com/)
- [Documentation Elastic](https://www.elastic.co/guide/)
- [Documentation OpenSearch](https://docs.opensearch.org/)
- [Documentation Python](https://docs.python.org/3/)

## 13. Conclusion

Ce projet permet de mettre en pratique une démarche DevOps associant automatisation des infrastructures, gestion de configuration, déploiement applicatif, conteneurisation et observabilité.

L'exercice 1 a permis d'automatiser le provisionnement d'une infrastructure AWS et le déploiement d'une application Angular avec Terraform et Ansible.

L'exercice 2 a permis de mettre en œuvre deux solutions d'indexation, d'analyse et de visualisation des journaux Nginx :

- Une solution locale avec Elasticsearch et Kibana.
- Une solution cloud complémentaire avec OpenSearch et OpenSearch Dashboards sur AWS EC2.

La réalisation AWS de l'exercice 2 illustre la réutilisation des compétences acquises dans l'exercice 1 pour répondre à un nouveau besoin technique.

Les tests d'idempotence, de persistance des données et de destruction des infrastructures complètent les validations fonctionnelles.

La documentation et l'organisation du dépôt facilitent la compréhension, la maintenance et la reproduction des différentes réalisations.

---

**Projet 5 — Expert DevOps**

Formation OpenClassrooms

Infrastructure as Code | Automatisation | Conteneurisation | Monitoring | Logging | AWS
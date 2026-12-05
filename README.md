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
- Analyse et visualisation des données.
- Gestion du cycle de vie des infrastructures.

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
│   └── docker/
│       ├── README.md
│       ├── docker-compose.yml
│       └── kibana/
│           └── dashboard-nginx.ndjson
├── preuves/
│   ├── exercice_1/
│   └── exercice_2/
├── .gitignore
└── README.md
```

Le dossier `preuves/` est conservé localement et exclu du dépôt Git.

## 3. Exercice 1 – Automatisation du provisionnement et du déploiement

### Objectif

Automatiser le provisionnement d'une infrastructure AWS et le déploiement d'une application Angular à l'aide de Terraform et d'Ansible.

### Technologies utilisées

- AWS EC2.
- Terraform.
- Ansible.
- Ubuntu.
- Nginx.
- Angular.

### Architecture

```text
Terraform --> Infrastructure AWS --> Instance EC2
                                          |
Ansible --------------------------------->|
                                          v
                                    Nginx + Angular
                                          ^
                                          |
                                      Navigateur
```

### Réalisations

- Provisionnement automatisé d'une instance EC2.
- Configuration des règles de sécurité AWS.
- Configuration de l'accès SSH.
- Installation et configuration de Nginx.
- Déploiement automatique de l'application Angular.
- Vérification de l'accessibilité HTTP.
- Validation de l'idempotence Ansible.
- Destruction complète des ressources provisionnées.

### Résultats

| Indicateur | Résultat |
|---|---|
| Ressources AWS provisionnées | 7 |
| Connectivité Ansible | Validée |
| Réponse HTTP | 200 OK |
| Modifications lors du deuxième déploiement Ansible | 0 |
| Ressources AWS détruites | 7 |
| Ressources restantes dans l'état Terraform | 0 |

L'infrastructure AWS a été détruite après les tests afin de préserver les crédits disponibles.

### Documentation

[Consulter la documentation complète de l'exercice 1](Exercice_1/README.md)

## 4. Exercice 2 – Monitoring et logging avec la stack ELK

### Objectif

Mettre en place une solution permettant d'indexer, d'explorer et de visualiser des journaux d'accès Nginx.

### Environnement Docker

La solution locale repose sur Docker Compose, Elasticsearch et Kibana.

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

### Réalisations

- Déploiement d'Elasticsearch et de Kibana.
- Importation des journaux Nginx.
- Création de l'index `nginx-access`.
- Exploration des données avec Discover.
- Création de trois visualisations.
- Création d'un tableau de bord de monitoring.
- Exportation des objets Kibana au format NDJSON.
- Conservation des données dans un volume Docker persistant.

### Visualisations réalisées

| Visualisation | Description |
|---|---|
| Donut | Répartition des verbes HTTP |
| Histogramme | Volume de données envoyées par tranche de 12 heures |
| Histogramme empilé | Top 5 des requêtes HTTP par tranche de 12 heures |

### Résultats

| Indicateur | Résultat |
|---|---|
| Documents indexés | 14 496 |
| Index Elasticsearch | nginx-access |
| Visualisations réalisées | 3 |
| Tableau de bord | Monitoring et logging - Nginx |
| Export Kibana | dashboard-nginx.ndjson |
| Persistance des données après redémarrage | Validée |

### Variante AWS

Une réalisation complémentaire avec Amazon OpenSearch Service et OpenSearch Dashboards est envisagée.

Sa mise en œuvre dépend de sa faisabilité technique et financière dans le cadre de l'offre gratuite AWS utilisée pour le projet.

### Documentation

- [Présentation générale de l'exercice 2](Exercice_2/README.md)
- [Documentation technique de l'environnement Docker](Exercice_2/docker/README.md)

## 5. Technologies et versions

| Technologie | Version utilisée |
|---|---|
| Ubuntu | 24.04 LTS |
| Terraform | 1.17.2 |
| AWS CLI | 2.41.0 |
| Ansible Core | 2.16.3 |
| Nginx | 1.24.0 |
| Docker | 29.8.0 |
| Docker Compose | 5.5.1 |
| Elasticsearch | 7.14.0 |
| Kibana | 7.14.0 |

## 6. Sécurité

Plusieurs mesures de sécurité ont été appliquées au cours de la réalisation du projet :

- Restriction des accès SSH.
- Authentification par clé SSH.
- Utilisation d'un profil AWS CLI dédié.
- Exclusion des identifiants et fichiers sensibles du dépôt Git.
- Exposition locale des services Elasticsearch et Kibana.
- Destruction des ressources AWS après utilisation.

Le fichier `.gitignore` permet notamment d'exclure les fichiers d'état Terraform, les fichiers de variables sensibles, les clés privées et les captures d'écran.

Les environnements réalisés sont destinés à un usage pédagogique et ne constituent pas des configurations de production.

## 7. Livrables

| Livrable | Emplacement |
|---|---|
| Configuration Terraform | `Exercice_1/aws/terraform/` |
| Configuration Ansible | `Exercice_1/aws/ansible/` |
| Documentation de l'exercice 1 | `Exercice_1/README.md` |
| Documentation de l'exercice 2 | `Exercice_2/README.md` |
| Configuration Docker Compose | `Exercice_2/docker/docker-compose.yml` |
| Documentation Docker | `Exercice_2/docker/README.md` |
| Export du tableau de bord Kibana | `Exercice_2/docker/kibana/dashboard-nginx.ndjson` |
| Captures de l'exercice 1 | `preuves/exercice_1/` |
| Captures de l'exercice 2 | `preuves/exercice_2/` |

Les captures d'écran sont conservées séparément du dépôt Git pour la présentation et l'évaluation du projet.

## 8. État d'avancement

| Réalisation | Statut |
|---|---|
| Exercice 1 – Infrastructure AWS | Terminé |
| Exercice 1 – Déploiement Ansible | Terminé |
| Exercice 1 – Test d'idempotence | Validé |
| Exercice 1 – Destruction des ressources | Validée |
| Exercice 2 – Environnement Docker | Terminé |
| Exercice 2 – Importation des logs | Terminée |
| Exercice 2 – Visualisations | Terminées |
| Exercice 2 – Tableau de bord | Terminé |
| Exercice 2 – Export Kibana | Réalisé |
| Exercice 2 – Variante AWS | À étudier |
| Documentation technique | Rédigée |

Les configurations Terraform, Ansible et Docker Compose ont été vérifiées après la réorganisation du projet.

Le redéploiement complet depuis la nouvelle arborescence et la réimportation du tableau de bord dans un nouvel environnement n'ont pas encore été testés.

## 9. Ressources pédagogiques

Les fichiers de départ, l'application Angular et les journaux Nginx sont fournis par OpenClassrooms.

- [Starter-kit du projet](https://github.com/OpenClassrooms-Student-Center/DevOps-4091)
- [Documentation Terraform](https://developer.hashicorp.com/terraform/docs)
- [Documentation Ansible](https://docs.ansible.com/)
- [Documentation AWS](https://docs.aws.amazon.com/)
- [Documentation Docker](https://docs.docker.com/)
- [Documentation Elastic](https://www.elastic.co/guide/)

## 10. Conclusion

Ce projet permet de mettre en pratique une démarche DevOps associant automatisation des infrastructures, gestion de configuration, déploiement applicatif, conteneurisation et observabilité.

Les réalisations démontrent la capacité à automatiser le cycle de vie d'une infrastructure cloud et à exploiter des journaux techniques pour construire des indicateurs de monitoring.

La documentation et l'organisation du dépôt facilitent la compréhension, la maintenance et la reproduction des différentes réalisations.
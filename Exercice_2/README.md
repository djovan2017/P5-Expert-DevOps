# Exercice 2 – Monitoring et logging avec la stack ELK

## 1. Présentation

Cet exercice s'inscrit dans le cadre du projet 5 de la formation Expert DevOps d'OpenClassrooms.

Il a pour objectif de mettre en place une solution de monitoring et de logging permettant d'explorer et de visualiser des journaux d'accès Nginx.

Deux implémentations ont été réalisées :

- Une solution locale avec Docker Compose, Elasticsearch et Kibana.
- Une solution cloud complémentaire avec OpenSearch et OpenSearch Dashboards sur AWS EC2.

La réalisation AWS reprend les pratiques d'automatisation mises en œuvre dans l'exercice 1, notamment le provisionnement avec Terraform et la gestion de configuration avec Ansible.

## 2. Objectifs

- Mettre en place un environnement de monitoring et de logging.
- Importer les journaux d'accès Nginx.
- Créer un index nommé `nginx-access`.
- Explorer les données indexées.
- Construire trois visualisations.
- Regrouper les visualisations dans un tableau de bord.
- Documenter la réalisation et fournir les captures d'écran demandées.
- Approfondir les compétences en automatisation et en déploiement cloud.
- Vérifier l'idempotence du déploiement AWS.
- Vérifier la persistance des données.
- Maîtriser le cycle de vie des ressources cloud.

## 3. Environnements de déploiement

Les deux environnements ont été déployés et testés.

| Environnement | Technologies | Statut |
|---|---|---|
| Local | Docker Compose, Elasticsearch, Kibana | Réalisé |
| Cloud AWS | EC2, Terraform, Ansible, Docker Compose, OpenSearch, OpenSearch Dashboards | Réalisé |

### 3.1. Environnement Docker

La solution locale repose sur Elasticsearch et Kibana, dans leur version 7.14.0.

Les services sont exécutés dans des conteneurs Docker et orchestrés avec Docker Compose.

Les journaux Nginx ont été importés depuis l'interface Kibana.

Les données sont conservées dans un volume Docker persistant.

Cette implémentation constitue la réalisation principale de l'exercice.

**Documentation technique : [Docker – Elasticsearch et Kibana](docker/README.md).**

### 3.2. Environnement AWS

La seconde réalisation repose sur OpenSearch et OpenSearch Dashboards, dans leur version 2.19.4.

Les services sont déployés sur une instance Amazon EC2 de type `m7i-flex.large`, située dans la région `eu-north-1` (Stockholm).

L'architecture repose sur les éléments suivants :

- Terraform pour le provisionnement de l'infrastructure.
- Ansible pour la configuration du serveur.
- Ubuntu 24.04 LTS comme système d'exploitation.
- Docker Compose pour le déploiement des services.
- OpenSearch pour l'indexation des données.
- OpenSearch Dashboards pour l'exploration et la visualisation.
- Python pour l'analyse et l'importation des journaux Nginx via l'API Bulk.
- SSH pour l'administration et l'accès distant aux services.
- Un volume Docker persistant hébergé sur un disque EBS chiffré.

Cette solution est une installation autogérée d'OpenSearch sur Amazon EC2. Elle ne repose pas sur le service managé Amazon OpenSearch Service.

Ce choix permet de réutiliser les pratiques Infrastructure as Code et de gestion de configuration de l'exercice 1, tout en conservant le compte AWS sur son plan gratuit.

L'infrastructure a été entièrement détruite après les tests afin de préserver les crédits AWS.

**Documentation technique : [AWS – OpenSearch et OpenSearch Dashboards](aws/README.md).**

## 4. Visualisations demandées

Les trois visualisations ont été réalisées dans les deux environnements.

| Visualisation | Objectif |
|---|---|
| Donut des verbes HTTP | Analyser la répartition des méthodes HTTP |
| Histogramme du volume de données | Mesurer la quantité de données envoyées par tranche de 12 heures |
| Histogramme empilé du top 5 des requêtes | Analyser la fréquence des cinq ressources les plus sollicitées par tranche de 12 heures |

### 4.1. Répartition des verbes HTTP

Cette visualisation représente la répartition des méthodes HTTP présentes dans les journaux Nginx.

Elle repose sur une agrégation du nombre de documents par méthode HTTP.

Les requêtes GET représentent environ 89,70 % du trafic observé, suivies des requêtes HEAD avec environ 9,98 %.

### 4.2. Volume de données envoyées

Cette visualisation représente la somme du champ `bytes` par tranche de 12 heures.

Elle permet d'observer les variations du volume de données transférées par le serveur HTTP au cours de la période analysée.

### 4.3. Top 5 des requêtes HTTP

Cette visualisation représente les cinq requêtes les plus fréquentes sur l'ensemble de la période sélectionnée.

Le nombre de requêtes est ensuite réparti par tranche de 12 heures dans un histogramme empilé.

### 4.4. Tableau de bord

Les trois visualisations sont regroupées dans un tableau de bord nommé :

**Monitoring et logging - Nginx**

La période d'analyse couvre les journaux historiques du 24 juin au 21 août 2024.

Dans les deux environnements, les requêtes générées par les histogrammes ont été contrôlées afin de vérifier l'utilisation effective d'un intervalle de 12 heures pour la période testée.

Dans OpenSearch Dashboards, cet intervalle peut évoluer automatiquement selon la période sélectionnée et les conditions d'affichage.

## 5. Organisation des fichiers

```text
Exercice_2/
├── README.md
├── docker/
│   ├── README.md
│   ├── docker-compose.yml
│   └── kibana/
│       └── dashboard-nginx.ndjson
└── aws/
    ├── README.md
    ├── ansible/
    │   ├── deploy.yml
    │   ├── hosts
    │   └── files/
    │       └── docker-compose.yml
    ├── opensearch/
    │   ├── dashboard-nginx.ndjson
    │   └── nginx-access-mapping.json
    ├── samples/
    │   └── nginx-access.log
    ├── scripts/
    │   └── import_nginx_logs.py
    └── terraform/
        ├── main.tf
        ├── outputs.tf
        ├── variables.tf
        ├── terraform.tfvars.example
        └── .terraform.lock.hcl
```

Le fichier `nginx-access.log` est destiné à être conservé localement et exclu du dépôt Git.

La procédure permettant de le télécharger depuis le starter-kit OpenClassrooms est disponible dans la documentation AWS.

Les fichiers de state Terraform, les configurations contenant des valeurs personnelles et les clés privées ne doivent pas être publiés.

## 6. Comparaison des deux implémentations

| Critère | Docker local | AWS EC2 |
|---|---|---|
| Hébergement | Poste de travail local | Instance EC2 |
| Moteur d'indexation | Elasticsearch 7.14.0 | OpenSearch 2.19.4 |
| Interface de visualisation | Kibana 7.14.0 | OpenSearch Dashboards 2.19.4 |
| Provisionnement | Environnement local existant | Terraform |
| Gestion de configuration | Docker Compose | Ansible et Docker Compose |
| Importation des logs | Interface Kibana | Python et API Bulk |
| Index | nginx-access | nginx-access |
| Documents indexés | 14 496 | 14 496 |
| Visualisations | 3 | 3 |
| Accès au dashboard | localhost:5601 | localhost:5602 via tunnel SSH |
| Persistance | Volume Docker local | Volume Docker sur EBS |
| Export du dashboard | NDJSON Kibana | NDJSON OpenSearch Dashboards |
| Consommation de ressources | Ressources du poste local | Ressources et crédits AWS |
| État de l'infrastructure | Environnement local conservé | Infrastructure détruite |

Les deux approches permettent d'analyser le même jeu de données et de produire les trois visualisations demandées.

L'approche AWS apporte une dimension supplémentaire en matière d'automatisation, d'administration distante et de gestion du cycle de vie de l'infrastructure.

## 7. Résultats obtenus

### 7.1. Environnement Docker local

La réalisation dans l'environnement Docker a permis :

- Le déploiement d'Elasticsearch et de Kibana.
- L'indexation de 14 496 documents.
- L'exploration des journaux Nginx.
- La création des trois visualisations demandées.
- La création du tableau de bord « Monitoring et logging - Nginx ».
- L'exportation des objets Kibana au format NDJSON.
- La conservation des données dans un volume Docker persistant.
- La récupération du dashboard après redémarrage des conteneurs.

### 7.2. Environnement AWS

La réalisation dans l'environnement AWS a permis :

- Le provisionnement de cinq ressources AWS avec Terraform.
- Le déploiement automatisé d'OpenSearch avec Ansible.
- La vérification de l'idempotence du playbook Ansible.
- L'accès aux services via des tunnels SSH.
- La création d'un mapping OpenSearch personnalisé.
- L'importation de 14 496 documents avec Python et l'API Bulk.
- L'exploration des journaux Nginx.
- La création des trois visualisations demandées.
- La création du tableau de bord « Monitoring et logging - Nginx ».
- La vérification de la persistance des données après arrêt et redémarrage de l'instance EC2.
- L'exportation de cinq objets sauvegardés au format NDJSON, sans référence manquante.
- La destruction des cinq ressources Terraform.
- La vérification de l'absence de ressources dans le state Terraform final.

### 7.3. Synthèse des validations techniques

| Validation | Résultat |
|---|---|
| Indexation des logs dans Elasticsearch | Réussie |
| Indexation des logs dans OpenSearch | Réussie |
| Nombre de documents dans chaque environnement | 14 496 |
| Dashboard Kibana | Réalisé |
| Dashboard OpenSearch Dashboards | Réalisé |
| Idempotence Ansible | Vérifiée |
| Persistance des données AWS après redémarrage | Vérifiée |
| Export des dashboards | Réalisé |
| Destruction de l'infrastructure AWS | Réussie |

## 8. Livrables

### 8.1. Implémentation Docker

Les livrables destinés au dépôt GitHub comprennent :

- Le fichier Docker Compose.
- La documentation technique.
- L'export du tableau de bord Kibana au format NDJSON.

Les quatre captures d'écran demandées sont conservées localement dans le dossier `preuves/exercice_2/` à la racine du projet.

```text
preuves/exercice_2/
├── 01-dashboard-complet.png
├── 02-donut-verbes-http.png
├── 03-histogramme-volume-donnees-12h.png
└── 04-histogramme-cumule-top5-requetes-12h.png
```

### 8.2. Implémentation AWS

Les livrables destinés au dépôt GitHub comprennent :

- Les fichiers de configuration Terraform.
- L'exemple de configuration des variables Terraform.
- L'inventaire Ansible.
- Le playbook de déploiement.
- Le fichier Docker Compose.
- Le script Python d'importation des logs.
- Le mapping OpenSearch.
- L'export du tableau de bord OpenSearch Dashboards.
- La documentation technique.

Les preuves complémentaires de la réalisation AWS sont conservées localement dans le dossier `preuves/exercice_2/aws/`.

Les captures d'écran ne sont pas publiées dans le dépôt GitHub.

## 9. Sécurité et gestion des coûts

Les environnements ont été configurés pour une utilisation pédagogique.

Les services Elasticsearch, Kibana, OpenSearch et OpenSearch Dashboards ne sont pas directement exposés sur Internet.

Dans l'environnement AWS :

- Les connexions SSH entrantes sont limitées à l'adresse IPv4 publique du poste d'administration.
- Les services conteneurisés sont accessibles via des tunnels SSH.
- Le disque EBS est chiffré.
- IMDSv2 est obligatoire.
- Les ressources sont détruites après utilisation.
- Aucun passage volontaire au plan payant AWS n'a été effectué.

Le coût définitif de l'expérimentation AWS n'a pas été établi.

## 10. Limites des implémentations

Les deux solutions sont destinées à un environnement de formation et ne constituent pas des architectures de production.

Les principales limites sont les suivantes :

- Architecture à nœud unique.
- Absence de haute disponibilité.
- Sécurité applicative désactivée.
- Importation ponctuelle de journaux historiques.
- Absence de collecte continue des logs.
- Absence de service Logstash dédié.
- Absence de supervision complète des métriques système et de tracing distribué.
- Restauration complète des dashboards dans de nouveaux environnements non testée.

Les exports NDJSON contiennent les objets de visualisation, mais pas les journaux Nginx indexés.

Les exports Kibana et OpenSearch Dashboards sont conservés séparément. Leur compatibilité entre les deux plateformes n'a pas été testée.

## 11. Conclusion

Les objectifs techniques de l'exercice 2 relatifs à l'indexation, à l'exploration et à la visualisation des journaux Nginx ont été réalisés dans l'environnement Docker local.

La variante AWS a également été réalisée avec succès et constitue un approfondissement complémentaire des compétences DevOps.

Elle a permis de réutiliser Terraform et Ansible, déjà employés dans l'exercice 1, afin d'automatiser le provisionnement, la configuration, le déploiement et la destruction d'une infrastructure cloud.

Les deux implémentations démontrent la capacité à exploiter un même jeu de données dans des environnements différents et à construire des tableaux de bord permettant d'analyser le trafic HTTP.

Les configurations, les scripts, les exports et les documentations techniques permettent de préparer la reproduction des deux environnements.

---

Projet P5 — Expert DevOps

OpenClassrooms — Exercice 2 — Monitoring et logging

Docker / Elasticsearch / Kibana

AWS / Terraform / Ansible / OpenSearch
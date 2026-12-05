# Exercice 2 – Monitoring et logging avec la stack ELK

## 1. Présentation

Cet exercice s'inscrit dans le cadre du projet 5 de la formation Expert DevOps d'OpenClassrooms.

Il a pour objectif de mettre en place une solution de monitoring et de logging permettant d'explorer et de visualiser des journaux d'accès Nginx.

## 2. Objectifs

- Mettre en place un environnement de monitoring et de logging.
- Importer les journaux d'accès Nginx.
- Créer un index nommé `nginx-access`.
- Explorer les données indexées.
- Construire trois visualisations.
- Regrouper les visualisations dans un tableau de bord.
- Documenter la réalisation et fournir les captures d'écran demandées.

## 3. Environnements de déploiement

Deux environnements sont envisagés pour cet exercice.

| Environnement | Technologies | Statut |
|---|---|---|
| Local | Docker Compose, Elasticsearch, Kibana | Réalisé |
| Cloud AWS | Amazon OpenSearch Service, OpenSearch Dashboards | À étudier |

La réalisation de la variante AWS dépend de sa disponibilité dans le cadre de l'offre gratuite AWS utilisée pour ce projet.

### 3.1. Environnement Docker

La solution locale repose sur Elasticsearch et Kibana, dans leur version 7.14.0.

La documentation technique complète est disponible dans le dossier [docker/](docker/README.md).

### 3.2. Environnement AWS

Une seconde réalisation est envisagée avec Amazon OpenSearch Service et OpenSearch Dashboards.

Cette variante permettra de comparer une solution conteneurisée locale avec une solution cloud managée.

Sa faisabilité technique et financière doit être vérifiée avant tout provisionnement.

## 4. Visualisations demandées

| Visualisation | Objectif |
|---|---|
| Donut des verbes HTTP | Analyser la répartition des méthodes HTTP |
| Histogramme du volume de données | Mesurer la quantité de données envoyées par tranche de 12 heures |
| Histogramme empilé du top 5 des requêtes | Analyser la fréquence des cinq ressources les plus sollicitées par tranche de 12 heures |

## 5. Organisation des fichiers

```text
Exercice_2/
├── README.md
└── docker/
    ├── README.md
    ├── docker-compose.yml
    └── kibana/
        └── dashboard-nginx.ndjson
```

Un dossier `aws/` sera ajouté si la réalisation de la variante AWS est possible.

## 6. Résultats obtenus

La réalisation dans l'environnement Docker a permis :

- L'indexation de 14 496 documents.
- L'exploration des journaux Nginx.
- La création des trois visualisations demandées.
- La création du tableau de bord « Monitoring et logging - Nginx ».
- L'exportation des objets Kibana au format NDJSON.
- La conservation des données dans un volume Docker persistant.

## 7. Livrables

Les quatre captures d'écran sont conservées localement dans le dossier `preuves/exercice_2/`, à la racine du projet.

Le fichier Docker Compose, la documentation technique et l'export du tableau de bord sont destinés au dépôt GitHub du projet.

## 8. Conclusion

Les objectifs techniques de l'exercice 2 ont été réalisés dans l'environnement Docker local.

La variante AWS constitue une réalisation complémentaire permettant d'approfondir les compétences en monitoring et logging dans un environnement cloud.
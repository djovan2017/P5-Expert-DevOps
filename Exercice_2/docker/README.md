# Projet 5 – Expert DevOps

## Exercice 2 – Monitoring et logging avec Elasticsearch et Kibana sur Docker

### 1. Présentation du projet

Cet exercice, réalisé dans le cadre de la formation Expert DevOps d'OpenClassrooms, a pour objectif de mettre en place une solution de monitoring et de logging permettant de collecter, indexer, explorer et visualiser des journaux d'accès Nginx.

La solution repose sur un environnement Docker Compose comprenant Elasticsearch et Kibana.

Les journaux Nginx sont importés dans Elasticsearch depuis l'interface Kibana afin de construire un tableau de bord permettant d'analyser le trafic HTTP.

### 2. Technologies utilisées

| Technologie | Version utilisée | Fonction |
|---|---|---|
| Ubuntu | 24.04 LTS | Système d'exploitation |
| Docker | 29.8.0 | Conteneurisation |
| Docker Compose | 5.5.1 | Orchestration des conteneurs |
| Elasticsearch | 7.14.0 | Indexation et recherche des logs |
| Kibana | 7.14.0 | Exploration et visualisation des données |
| Nginx | Journaux d'accès fournis | Source des données |
| Git | — | Gestion de versions |

### 3. Architecture de la solution

```text
Fichier nginx-access.log
          |
          v
Importation depuis Kibana
          |
          v
Elasticsearch : 9200
Index : nginx-access
          |
          v
Kibana : 5601
          |
          v
Dashboard de monitoring
          |
          v
Navigateur web
```

Les deux conteneurs communiquent à travers un réseau Docker de type bridge.

Les données Elasticsearch sont conservées dans un volume Docker persistant.

Bien que cet exercice s'inscrive dans le contexte de la stack ELK, aucun conteneur Logstash indépendant n'est déployé. L'importation des journaux est réalisée directement depuis Kibana.

### 4. Structure du projet

```text
Projet_5/
├── Exercice_1/
├── Exercice_2/
│   ├── README.md
│   └── docker/
│       ├── README.md
│       ├── docker-compose.yml
│       └── kibana/
│           └── dashboard-nginx.ndjson
├── preuves/
│   └── exercice_2/
├── .gitignore
└── README.md
```

Le fichier `docker-compose.yml` définit l'environnement Elasticsearch et Kibana.

Le fichier `dashboard-nginx.ndjson` contient les objets Kibana exportés afin de permettre la réutilisation du tableau de bord.

### 5. Prérequis

- Docker installé et opérationnel.
- Docker Compose installé.
- Un navigateur web.
- Une connexion Internet.
- Des ressources matérielles suffisantes pour exécuter Elasticsearch et Kibana.

Vérifier les versions installées :

```bash
docker --version
docker compose version
```

Vérifier les ressources disponibles :

```bash
free -h
nproc
df -h .
```

### 6. Configuration Docker Compose

L'environnement repose sur deux services.

| Service | Image | Port local |
|---|---|---|
| Elasticsearch | elasticsearch:7.14.0 | 9200 et 9300 |
| Kibana | kibana:7.14.0 | 5601 |

La configuration comprend également :

- Un réseau Docker `elk`.
- Un volume persistant `esdata`.
- Une configuration Elasticsearch en mode single-node.
- Une mémoire JVM de 512 Mo.
- Une exposition des ports limitée à l'interface locale `127.0.0.1`.

Le projet Docker Compose est nommé `docker`.

Les ressources Docker associées sont :

| Ressource | Nom |
|---|---|
| Conteneur Elasticsearch | elasticsearch |
| Conteneur Kibana | kibana |
| Réseau Docker | docker_elk |
| Volume persistant | docker_esdata |

### 7. Démarrage de l'environnement

Depuis la racine du projet :

```bash
cd Exercice_2/docker
```

Valider la configuration Docker Compose :

```bash
docker compose config --quiet
```

Démarrer les services :

```bash
docker compose up -d
```

Vérifier l'état des conteneurs :

```bash
docker compose ps
```

Consulter les journaux des services si nécessaire :

```bash
docker compose logs --tail=50 elasticsearch
docker compose logs --tail=50 kibana
```

Vérifier le fonctionnement d'Elasticsearch :

```bash
curl -sS 'http://localhost:9200/?pretty'
```

Vérifier l'état du cluster :

```bash
curl -sS 'http://localhost:9200/_cluster/health?pretty'
```

### 8. Accès à Kibana

Ouvrir un navigateur web et accéder à :

```text
http://localhost:5601
```

Attendre la fin de l'initialisation de Kibana avant de poursuivre.

### 9. Récupération des journaux Nginx

Le fichier de journaux utilisé est fourni par OpenClassrooms dans le starter-kit du projet.

Dépôt source :

```text
OpenClassrooms-Student-Center/DevOps-4091
```

Emplacement du fichier dans le starter-kit :

```text
Exercice_2/samples/nginx-access.log
```

Depuis le dossier `Exercice_2/docker/`, télécharger le fichier dans un répertoire temporaire :

```bash
curl -fL \
  https://raw.githubusercontent.com/OpenClassrooms-Student-Center/DevOps-4091/refs/heads/main/Exercice_2/samples/nginx-access.log \
  -o /tmp/nginx-access.log
```

Le fichier contient des journaux d'accès HTTP générés par un serveur Nginx.

### 10. Importation des logs dans Elasticsearch

Depuis Kibana :

1. Accéder à la fonctionnalité d'importation de fichiers.
2. Sélectionner le fichier `nginx-access.log`.
3. Laisser Kibana analyser la structure des journaux.
4. Vérifier les champs détectés.
5. Importer les données dans un index nommé `nginx-access`.
6. Créer le modèle d'index associé.
7. Utiliser le champ `@timestamp` comme champ temporel.

L'importation permet d'indexer les journaux dans Elasticsearch et de les rendre disponibles dans Kibana.

Vérifier l'existence de l'index :

```bash
curl -sS 'http://localhost:9200/_cat/indices?v'
```

Vérifier le nombre de documents indexés :

```bash
curl -sS 'http://localhost:9200/nginx-access/_count?pretty'
```

Résultat obtenu lors de la réalisation :

```json
{
  "count": 14496,
  "_shards": {
    "total": 1,
    "successful": 1,
    "skipped": 0,
    "failed": 0
  }
}
```

Au total, 14 496 documents ont été indexés.

### 11. Exploration des données avec Discover

Dans Kibana, accéder à Discover et sélectionner le modèle d'index `nginx-access`.

Les principaux champs utilisés pour les visualisations sont :

| Champ | Description |
|---|---|
| `@timestamp` | Date et heure de la requête |
| `verb` | Méthode HTTP utilisée |
| `request` | Ressource demandée |
| `bytes` | Quantité de données envoyées |

Configurer une période couvrant l'intégralité des journaux.

Période observée lors de la réalisation :

- Début : 24 juin 2024 à 13:39:38.
- Fin : 21 août 2024 à 15:44:15.
- Fuseau horaire : Europe/Paris.

Les données étant historiques, la période proposée par défaut dans Kibana doit être adaptée.

### 12. Création des visualisations

Trois visualisations ont été réalisées conformément aux objectifs de l'exercice.

#### 12.1. Répartition des verbes HTTP

Objectif : identifier la distribution des différentes méthodes HTTP utilisées.

| Paramètre | Configuration |
|---|---|
| Nom | Répartition des verbes HTTP |
| Type | Donut |
| Métrique | Count |
| Agrégation | Terms |
| Champ | `verb` |
| Ordre | Décroissant |
| Nombre maximal de termes | 20 |
| Valeurs manquantes | Non renseigné |

Cette visualisation permet notamment d'identifier les méthodes GET, HEAD, POST et PUT.

Les résultats montrent une prédominance des requêtes GET, représentant environ 89,7 % des documents.

Les requêtes HEAD représentent environ 9,98 % des documents.

#### 12.2. Volume de données envoyées par tranche de 12 heures

Objectif : analyser la quantité totale de données envoyées par le serveur HTTP au cours du temps.

| Paramètre | Configuration |
|---|---|
| Nom | Volume de données envoyées par tranche de 12 heures |
| Type | Histogramme vertical |
| Métrique | Sum |
| Champ de la métrique | `bytes` |
| Axe horizontal | Date Histogram |
| Champ temporel | `@timestamp` |
| Intervalle | 12 heures |
| Unité | Octets |
| Fuseau horaire | Europe/Paris |

La visualisation représente la somme des octets envoyés pour chaque période de 12 heures.

Il ne s'agit pas d'une somme cumulative depuis le début de la période, mais d'un total calculé indépendamment pour chaque tranche horaire.

La requête Elasticsearch générée par Kibana a été inspectée afin de confirmer l'utilisation de l'intervalle fixe suivant :

```json
"fixed_interval": "12h"
```

#### 12.3. Top 5 des requêtes HTTP par tranche de 12 heures

Objectif : identifier les cinq ressources les plus sollicitées et visualiser leur fréquence au cours du temps.

| Paramètre | Configuration |
|---|---|
| Nom | Top 5 des requêtes HTTP par tranche de 12 heures |
| Type | Histogramme vertical empilé |
| Métrique | Count |
| Agrégation des séries | Terms |
| Champ | `request` |
| Nombre de termes | 5 |
| Ordre | Décroissant |
| Axe horizontal | Date Histogram |
| Champ temporel | `@timestamp` |
| Intervalle | 12 heures |
| Mode d'affichage | Stacked |

Les cinq requêtes les plus fréquentes sont sélectionnées sur l'ensemble de la période analysée.

Le nombre de requêtes correspondant à chacune de ces ressources est ensuite calculé par tranche de 12 heures.

L'affichage empilé permet de comparer leur contribution au volume total des requêtes représentées.

### 13. Création du tableau de bord

Les trois visualisations ont été regroupées dans un tableau de bord nommé :

**Monitoring et logging - Nginx**

Organisation du tableau de bord :

```text
+------------------------+------------------------+
| Répartition des        | Volume de données      |
| verbes HTTP            | envoyées par 12 h      |
| Donut                  | Histogramme            |
+------------------------+------------------------+
|                                                 |
| Top 5 des requêtes HTTP par tranche de 12 h     |
| Histogramme empilé                              |
|                                                 |
+-------------------------------------------------+
```

Ce tableau de bord permet de disposer d'une vue synthétique du trafic HTTP, du volume de données transférées et des ressources les plus sollicitées.

### 14. Exportation et réutilisation du tableau de bord

Le tableau de bord et ses objets associés ont été exportés depuis Kibana, dans la section Stack Management, puis Saved Objects.

Le fichier d'export est disponible dans :

```text
Exercice_2/docker/kibana/dashboard-nginx.ndjson
```

Les objets sélectionnés pour l'exportation sont :

- Le modèle d'index `nginx-access`.
- La visualisation des verbes HTTP.
- La visualisation du volume de données.
- La visualisation du top 5 des requêtes.
- Le tableau de bord complet.

Pour réutiliser le tableau de bord dans un environnement Kibana compatible :

1. Démarrer Elasticsearch et Kibana.
2. Importer les journaux Nginx dans l'index `nginx-access`.
3. Accéder à Stack Management.
4. Ouvrir Saved Objects.
5. Sélectionner Import.
6. Importer le fichier `dashboard-nginx.ndjson`.
7. Résoudre les éventuels conflits d'objets.
8. Ouvrir le tableau de bord.
9. Configurer la période temporelle appropriée.

Le fichier NDJSON contient les objets de configuration Kibana et non les journaux Nginx eux-mêmes.

La réimportation complète dans un nouvel environnement reste à tester.

### 15. Persistance des données

Elasticsearch utilise un volume Docker nommé :

```text
docker_esdata
```

Ce volume permet de conserver les données indexées et les objets Kibana indépendamment du cycle de vie des conteneurs.

Vérifier son existence :

```bash
docker volume inspect docker_esdata
```

Le volume est monté dans le conteneur Elasticsearch à l'emplacement suivant :

```text
/usr/share/elasticsearch/data
```

### 16. Réorganisation et récupération de l'environnement

L'environnement Docker avait initialement été démarré depuis le starter-kit placé dans le répertoire temporaire `/tmp/`.

Le fichier Docker Compose initial n'étant plus disponible, sa configuration a été reconstruite à partir des informations des conteneurs existants.

Le fichier reconstruit a été enregistré dans le répertoire permanent :

```text
Exercice_2/docker/docker-compose.yml
```

Les conteneurs Elasticsearch et Kibana ont été redémarrés sans supprimer le volume persistant.

Les vérifications suivantes ont été réalisées le 5 décembre 2026 :

- Récupération du volume Docker existant.
- Redémarrage d'Elasticsearch.
- Vérification des 14 496 documents indexés.
- Redémarrage de Kibana.
- Récupération du tableau de bord et des trois visualisations.
- Validation du fichier Docker Compose reconstruit.
- Reconnaissance des conteneurs depuis le nouvel emplacement.

Depuis la racine du projet :

```bash
docker compose -f Exercice_2/docker/docker-compose.yml config --quiet
```

```bash
docker compose -f Exercice_2/docker/docker-compose.yml ps
```

Les deux conteneurs ont été correctement reconnus et étaient en cours d'exécution.

Aucune perte de documents n'a été constatée.

Le redéploiement complet depuis le fichier Compose reconstruit n'a pas encore été testé.

### 17. Gestion de l'environnement Docker

Les commandes suivantes doivent être exécutées depuis le dossier `Exercice_2/docker/`.

Afficher les conteneurs :

```bash
docker compose ps
```

Afficher leur consommation de ressources :

```bash
docker stats --no-stream elasticsearch kibana
```

Arrêter temporairement les services :

```bash
docker compose stop
```

Redémarrer les conteneurs existants :

```bash
docker compose start
```

Supprimer les conteneurs et le réseau tout en conservant le volume nommé :

```bash
docker compose down
```

Ne pas utiliser la commande `docker compose down -v` si les données Elasticsearch doivent être conservées.

La suppression du volume entraînerait la perte des documents indexés et des objets Kibana stockés dans Elasticsearch.

### 18. Sécurité

Les mesures suivantes ont été retenues pour cet environnement pédagogique :

- Exposition des services uniquement sur `127.0.0.1`.
- Isolation des services dans des conteneurs Docker.
- Utilisation d'un réseau Docker dédié.
- Exclusion des fichiers sensibles du dépôt Git.

L'authentification Elasticsearch est désactivée pour simplifier la réalisation de l'exercice.

Les versions Elasticsearch et Kibana utilisées correspondent à l'environnement pédagogique de réalisation.

Cette configuration est destinée à un usage local et ne doit pas être exposée directement sur Internet ni utilisée telle quelle en production.

### 19. Résultats obtenus

| Objectif | Résultat |
|---|---|
| Démarrage d'Elasticsearch | Validé |
| Démarrage de Kibana | Validé |
| Importation des logs Nginx | Validée |
| Création de l'index `nginx-access` | Validée |
| Indexation de 14 496 documents | Validée |
| Exploration des données | Validée |
| Donut des verbes HTTP | Validé |
| Histogramme du volume de données par 12 h | Validé |
| Histogramme empilé du top 5 par 12 h | Validé |
| Création du tableau de bord | Validée |
| Exportation des objets Kibana | Réalisée |
| Persistance des données après redémarrage | Validée |
| Validation du fichier Docker Compose reconstruit | Validée |

### 20. Captures d'écran

Les quatre captures d'écran demandées sont conservées localement dans le dossier `preuves/exercice_2/`, à la racine du projet.

| Fichier | Description |
|---|---|
| `01-dashboard-complet.png` | Tableau de bord complet |
| `02-donut-verbes-http.png` | Répartition des verbes HTTP |
| `03-histogramme-volume-donnees-12h.png` | Volume de données par tranche de 12 heures |
| `04-histogramme-cumule-top5-requetes-12h.png` | Histogramme empilé du top 5 des requêtes |

Les captures d'écran sont exclues du dépôt Git et conservées séparément pour la présentation du projet.

### 21. Conclusion

Cet exercice permet de mettre en pratique plusieurs compétences essentielles du DevOps :

- Conteneurisation avec Docker.
- Orchestration avec Docker Compose.
- Centralisation et indexation des journaux.
- Exploration des données.
- Monitoring du trafic HTTP.
- Création de visualisations.
- Construction de tableaux de bord.
- Persistance des données.

L'association d'Elasticsearch et de Kibana permet de transformer des journaux techniques bruts en indicateurs exploitables pour analyser l'activité d'un serveur web.

Les trois visualisations demandées et le tableau de bord complet ont été réalisés avec succès dans l'environnement Docker local.
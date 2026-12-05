# Exercice 2 — Monitoring et logging avec OpenSearch sur AWS

## 1. Présentation

Ce projet est réalisé dans le cadre du projet P5 de la formation Expert DevOps d'OpenClassrooms.

L'objectif est de mettre en place une solution de centralisation, d'indexation, d'analyse et de visualisation des logs d'accès d'un serveur Nginx.

Cette implémentation AWS constitue un complément à la solution locale réalisée avec Elasticsearch et Kibana.

Elle reprend la démarche d'automatisation utilisée dans l'exercice 1 :

- Provisionnement de l'infrastructure avec Terraform.
- Configuration du serveur avec Ansible.
- Déploiement des services avec Docker Compose.
- Validation du fonctionnement des services.
- Destruction de l'infrastructure après utilisation.

La solution repose sur une installation autogérée d'OpenSearch sur Amazon EC2, et non sur le service managé Amazon OpenSearch Service.

## 2. Objectifs

- Automatiser le provisionnement d'une infrastructure AWS.
- Automatiser l'installation et le déploiement d'OpenSearch.
- Centraliser les logs d'accès Nginx.
- Structurer les données à l'aide d'un mapping.
- Explorer les données indexées.
- Construire un dashboard composé de trois visualisations.
- Vérifier l'idempotence du déploiement Ansible.
- Vérifier la persistance des données.
- Maîtriser la consommation des crédits AWS.

## 3. Technologies utilisées

| Technologie | Version ou configuration | Rôle |
|---|---|---|
| AWS EC2 | m7i-flex.large | Hébergement de la solution |
| Ubuntu | 24.04 LTS | Système d'exploitation |
| Terraform | 1.17.2 | Infrastructure as Code |
| Provider AWS | 6.75.0 | Gestion des ressources AWS |
| Ansible Core | 2.16.3 | Gestion de configuration |
| Docker | Installation via APT | Conteneurisation |
| Docker Compose | Version 2 sur EC2 | Orchestration des conteneurs |
| OpenSearch | 2.19.4 | Indexation et recherche |
| OpenSearch Dashboards | 2.19.4 | Exploration et visualisation |
| Python | 3.12.3 en local | Traitement et importation des logs |
| SSH | ED25519 | Administration et accès sécurisé |

## 4. Architecture technique

```text
Poste de travail local
│
├── Terraform
│   └── Provisionnement AWS
│
├── Ansible
│   └── Configuration distante via SSH
│
├── Script Python
│   └── Importation des logs via API Bulk
│
├── Navigateur : localhost:5602
│   └── Tunnel SSH vers OpenSearch Dashboards
│
└── API : localhost:9201
    └── Tunnel SSH vers OpenSearch

AWS — eu-north-1 (Stockholm)
│
└── VPC par défaut
    │
    └── Security Group
        │
        └── Instance EC2 m7i-flex.large
            │
            ├── Ubuntu 24.04 LTS
            │
            ├── Docker Compose
            │   ├── OpenSearch : 9200
            │   └── OpenSearch Dashboards : 5601
            │
            └── Volume EBS gp3 de 20 Go
                └── Volume Docker persistant
```

## 5. Choix de l'infrastructure

L'instance EC2 sélectionnée est de type `m7i-flex.large`.

| Caractéristique | Configuration |
|---|---|
| Région | eu-north-1 — Stockholm |
| Architecture | x86-64 |
| Processeurs virtuels | 2 vCPU |
| Mémoire vive | 8 Gio |
| Stockage | EBS gp3 de 20 Go |
| Chiffrement du disque | Activé |
| IMDSv2 | Obligatoire |
| Accès distant | SSH |
| Suppression du disque à la résiliation | Activée |

Le choix de cette instance est motivé par les besoins en mémoire d'OpenSearch et d'OpenSearch Dashboards.

Contrairement à l'exercice 1, qui héberge une application Angular statique avec Nginx, cet exercice nécessite davantage de ressources pour l'indexation et l'analyse des données.

Le type d'instance figurait parmi les types éligibles au Free Tier retournés par AWS CLI lors de la préparation du projet.

Cette éligibilité ne garantit pas une absence de consommation des crédits AWS.

## 6. Organisation des fichiers

```text
aws/
├── ansible/
│   ├── deploy.yml
│   ├── files/
│   │   └── docker-compose.yml
│   └── hosts
├── opensearch/
│   ├── dashboard-nginx.ndjson
│   └── nginx-access-mapping.json
├── samples/
│   └── nginx-access.log
├── scripts/
│   └── import_nginx_logs.py
├── terraform/
│   ├── main.tf
│   ├── outputs.tf
│   ├── variables.tf
│   ├── terraform.tfvars.example
│   └── .terraform.lock.hcl
└── README.md
```

Le fichier source des logs est conservé localement et peut être téléchargé depuis le starter-kit OpenClassrooms.

Les fichiers Terraform contenant des valeurs personnelles, les fichiers de state, les clés privées et les captures d'écran ne sont pas destinés à être publiés dans le dépôt Git.

## 7. Prérequis

Le poste de travail doit disposer des éléments suivants :

- Terraform.
- AWS CLI.
- Ansible.
- Python 3.
- Un client SSH.
- Un compte AWS.
- Des autorisations IAM adaptées à la gestion des ressources EC2.
- Une paire de clés SSH ED25519.

Les commandes suivantes sont exécutées depuis la racine du projet.

### Configuration du profil AWS

```bash
aws configure --profile p5-devops
```

Vérification de l'authentification :

```bash
aws sts get-caller-identity --profile p5-devops
```

### Création de la clé SSH si elle n'existe pas

```bash
ssh-keygen -t ed25519 -f ~/.ssh/p5_aws_ed25519 -C "p5-expert-devops"
```

Ne pas écraser une clé existante utilisée par le projet.

## 8. Provisionnement avec Terraform

### 8.1. Configuration des variables

```bash
cp Exercice_2/aws/terraform/terraform.tfvars.example \
   Exercice_2/aws/terraform/terraform.tfvars
```

Renseigner son adresse IPv4 publique dans le fichier `terraform.tfvars`, avec un masque `/32`.

Exemple :

```hcl
ssh_allowed_cidr = "203.0.113.10/32"
```

Cette adresse est un exemple documentaire et doit être remplacée.

### 8.2. Initialisation et validation

```bash
terraform -chdir=Exercice_2/aws/terraform init

terraform -chdir=Exercice_2/aws/terraform fmt -check

terraform -chdir=Exercice_2/aws/terraform validate
```

### 8.3. Planification

```bash
terraform -chdir=Exercice_2/aws/terraform plan
```

Résultat obtenu lors du projet :

```text
Plan: 5 to add, 0 to change, 0 to destroy.
```

### 8.4. Création de l'infrastructure

```bash
terraform -chdir=Exercice_2/aws/terraform apply
```

Résultat obtenu :

```text
Apply complete! Resources: 5 added, 0 changed, 0 destroyed.
```

Les ressources créées sont :

- Une instance EC2.
- Une paire de clés AWS.
- Un groupe de sécurité.
- Une règle de trafic entrant SSH.
- Une règle de trafic sortant.

### 8.5. Récupération des informations

```bash
terraform -chdir=Exercice_2/aws/terraform output
```

Récupération de l'adresse IP publique :

```bash
terraform -chdir=Exercice_2/aws/terraform output -raw public_ip
```

L'adresse IP doit être reportée dans l'inventaire Ansible.

Après un arrêt et un redémarrage de l'instance, l'adresse IP publique peut changer. Il convient alors de récupérer l'adresse actuelle auprès d'AWS et de mettre à jour l'inventaire.

## 9. Déploiement avec Ansible

### 9.1. Configuration de l'inventaire

Fichier `Exercice_2/aws/ansible/hosts` :

```ini
[monitoring]
opensearch-vm ansible_host=203.0.113.10

[monitoring:vars]
ansible_user=ubuntu
ansible_port=22
ansible_ssh_private_key_file=~/.ssh/p5_aws_ed25519
ansible_python_interpreter=/usr/bin/python3
```

Remplacer l'adresse IP d'exemple par celle de l'instance EC2.

### 9.2. Vérification de la connectivité

```bash
ansible -i Exercice_2/aws/ansible/hosts monitoring -m ping
```

Résultat obtenu :

```text
SUCCESS
ping: pong
```

### 9.3. Validation du playbook

```bash
ansible-playbook \
  -i Exercice_2/aws/ansible/hosts \
  Exercice_2/aws/ansible/deploy.yml \
  --syntax-check
```

### 9.4. Exécution du déploiement

```bash
ansible-playbook \
  -i Exercice_2/aws/ansible/hosts \
  Exercice_2/aws/ansible/deploy.yml
```

Le playbook automatise :

- La mise à jour du cache APT.
- L'installation de Docker et Docker Compose.
- L'activation du service Docker.
- La vérification du paramètre `vm.max_map_count`.
- La création du répertoire `/opt/p5-opensearch`.
- Le transfert du fichier Docker Compose.
- La validation de la configuration Compose.
- Le démarrage des conteneurs.
- La vérification de la disponibilité des services.

### 9.5. Résultat du premier déploiement

```text
ok=12 changed=5 unreachable=0 failed=0
```

### 9.6. Vérification de l'idempotence

Une seconde exécution du même playbook a donné :

```text
ok=12 changed=0 unreachable=0 failed=0
```

Ce résultat démontre l'idempotence du déploiement dans les conditions testées.

## 10. Déploiement des services avec Docker Compose

Deux conteneurs sont déployés :

| Conteneur | Image | Port sur EC2 |
|---|---|---|
| opensearch | opensearchproject/opensearch:2.19.4 | 127.0.0.1:9200 |
| opensearch-dashboards | opensearchproject/opensearch-dashboards:2.19.4 | 127.0.0.1:5601 |

La configuration comprend :

- Un réseau Docker dédié.
- Un volume Docker persistant.
- Un cluster OpenSearch à nœud unique.
- Une mémoire JVM de 2 Gio pour OpenSearch.
- Une politique de redémarrage `unless-stopped`.

Vérification des conteneurs :

```bash
ansible -i Exercice_2/aws/ansible/hosts monitoring \
  --become -m command -a 'docker ps'
```

Les deux conteneurs ont été observés en cours d'exécution.

## 11. Sécurisation des accès

Les ports OpenSearch et OpenSearch Dashboards ne sont pas directement exposés sur Internet.

Le groupe de sécurité AWS autorise uniquement les connexions SSH entrantes depuis l'adresse IPv4 publique du poste d'administration.

Les ports des conteneurs sont publiés exclusivement sur l'interface locale de l'instance EC2.

### 11.1. Tunnel SSH pour OpenSearch Dashboards

Récupérer la commande générée par Terraform :

```bash
terraform -chdir=Exercice_2/aws/terraform output -raw ssh_tunnel_command
```

Exécuter la commande retournée.

Exemple :

```bash
ssh -i ~/.ssh/p5_aws_ed25519 \
  -N -o ExitOnForwardFailure=yes \
  -L 127.0.0.1:5602:127.0.0.1:5601 \
  ubuntu@203.0.113.10
```

Accéder ensuite à :

```text
http://localhost:5602
```

### 11.2. Tunnel SSH pour l'API OpenSearch

Dans un second terminal :

```bash
ssh -i ~/.ssh/p5_aws_ed25519 \
  -N -o ExitOnForwardFailure=yes \
  -L 127.0.0.1:9201:127.0.0.1:9200 \
  ubuntu@203.0.113.10
```

Vérifier la disponibilité de l'API :

```bash
curl -fsS http://127.0.0.1:9201/?pretty
```

Les adresses IP d'exemple doivent être remplacées par l'adresse actuelle de l'instance.

### 11.3. Limites de sécurité

Les plugins de sécurité OpenSearch et OpenSearch Dashboards sont désactivés dans cet environnement pédagogique temporaire.

Les communications internes ne disposent donc pas d'une authentification applicative ni d'un chiffrement TLS propre à OpenSearch.

L'accès distant est protégé par le tunnel SSH et le groupe de sécurité AWS.

Cette configuration n'est pas destinée à un environnement de production.

## 12. Importation des logs Nginx

### 12.1. Récupération du fichier source

```bash
mkdir -p Exercice_2/aws/samples

curl -fL \
  https://raw.githubusercontent.com/OpenClassrooms-Student-Center/DevOps-4091/refs/heads/main/Exercice_2/samples/nginx-access.log \
  -o Exercice_2/aws/samples/nginx-access.log
```

Vérification du nombre de lignes :

```bash
wc -l Exercice_2/aws/samples/nginx-access.log
```

Résultat obtenu :

```text
14496
```

### 12.2. Création du mapping

Le mapping définit explicitement les types des champs indexés.

| Champ | Type |
|---|---|
| @timestamp | date |
| clientip | ip |
| verb | keyword |
| request | keyword |
| httpversion | keyword |
| response | integer |
| bytes | long |
| referrer | keyword |
| agent | keyword |
| message | text |

L'index utilise un shard primaire et aucune réplique.

Cette configuration est adaptée au cluster pédagogique à nœud unique.

### 12.3. Création de l'index

```bash
curl -fsS -X PUT \
  "http://127.0.0.1:9201/nginx-access?pretty" \
  -H "Content-Type: application/json" \
  --data-binary @Exercice_2/aws/opensearch/nginx-access-mapping.json
```

L'index créé se nomme `nginx-access`.

Cette commande est destinée à la création initiale de l'index.

### 12.4. Script Python d'importation

Le script `import_nginx_logs.py` utilise exclusivement la bibliothèque standard Python.

Son fonctionnement comprend :

1. Lecture du fichier source.
2. Analyse des lignes avec une expression régulière.
3. Conversion des dates au format ISO 8601.
4. Conversion des champs numériques.
5. Extraction des méthodes et des chemins HTTP.
6. Construction des documents JSON.
7. Importation via l'API Bulk par lots de 1 000 documents.
8. Actualisation de l'index.
9. Affichage du bilan d'importation.

Les identifiants des documents correspondent aux numéros de ligne du fichier source.

Cette stratégie permet de remplacer les documents existants lors d'une nouvelle importation du même fichier, plutôt que de créer des doublons avec de nouveaux identifiants. Une réimportation complète n'a pas été testée.

### 12.5. Exécution du script

```bash
python3 Exercice_2/aws/scripts/import_nginx_logs.py
```

Résultat obtenu :

```text
Index cible        : nginx-access
Lignes analysees   : 14496
Documents importes : 14496
Importation terminee avec succes.
```

### 12.6. Vérification de l'indexation

```bash
curl -fsS \
  "http://127.0.0.1:9201/nginx-access/_count?pretty"
```

Résultat obtenu :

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

## 13. Exploration des données

Dans OpenSearch Dashboards, un index pattern `nginx-access*` a été créé.

Le champ temporel sélectionné est `@timestamp`.

La période d'analyse couvre les logs du 24 juin au 21 août 2024, dans le fuseau horaire Europe/Paris.

L'interface Discover permet d'explorer :

- Les méthodes HTTP.
- Les chemins des requêtes.
- Les codes de réponse.
- Les volumes de données transférées.
- Les adresses IP clientes.
- Les agents utilisateurs.
- La répartition temporelle des événements.

L'exploration a confirmé la présence de 14 496 documents.

## 14. Création des visualisations

### 14.1. Répartition des verbes HTTP

Type : diagramme circulaire en anneau.

Configuration :

- Métrique : Count.
- Agrégation : Terms.
- Champ : `verb`.
- Tri : nombre de documents décroissant.
- Taille maximale : 20 catégories.
- Valeurs manquantes : Non renseigné.

Résultats :

| Méthode HTTP | Nombre | Pourcentage |
|---|---:|---:|
| GET | 13 003 | 89,70 % |
| HEAD | 1 447 | 9,98 % |
| POST | 34 | 0,23 % |
| PUT | 6 | 0,04 % |
| Non renseigné | 6 | 0,04 % |
| Total | 14 496 | Environ 100 % |

Les écarts éventuels dans le total des pourcentages sont dus aux arrondis.

Les requêtes GET représentent la majorité du trafic observé.

### 14.2. Volume de données envoyées par tranche de 12 heures

Type : histogramme vertical.

Configuration :

- Métrique : Sum.
- Champ : `bytes`.
- Agrégation temporelle : Date Histogram.
- Champ temporel : `@timestamp`.
- Intervalle observé : 12 heures.
- Unité : octets.

Cette visualisation permet d'analyser les variations du volume de données envoyé par le serveur HTTP.

La requête générée a été vérifiée avec l'outil Inspect et contenait un intervalle `fixed_interval` de `12h`.

L'intervalle minimal configuré dans l'interface est d'une heure. L'intervalle effectif de 12 heures correspond à la période et aux conditions d'affichage testées. Il peut évoluer si la période d'analyse change.

### 14.3. Top 5 des requêtes HTTP par tranche de 12 heures

Type : histogramme vertical empilé.

Configuration :

- Métrique : Count.
- Agrégation des séries : Terms.
- Champ : `request`.
- Taille : 5.
- Tri : nombre de documents décroissant.
- Agrégation temporelle : Date Histogram.
- Champ temporel : `@timestamp`.
- Intervalle observé : 12 heures.
- Mode d'affichage : empilé.

Les cinq requêtes les plus fréquentes sont déterminées sur l'ensemble de la période sélectionnée, puis leur fréquence est représentée par tranche de 12 heures.

Il ne s'agit pas d'un nouveau classement indépendant pour chaque tranche horaire.

La requête générée a également été contrôlée avec l'outil Inspect.

Comme pour la visualisation précédente, l'intervalle effectif dépend de la période et des conditions d'affichage.

## 15. Dashboard final

Le dashboard créé se nomme :

**Monitoring et logging - Nginx**

Il rassemble les trois visualisations :

- Répartition des verbes HTTP.
- Volume de données envoyées par tranche de 12 heures.
- Top 5 des requêtes HTTP par tranche de 12 heures.

Les visualisations permettent de disposer d'une vue synthétique du trafic HTTP, des volumes transférés et des ressources les plus sollicitées.

## 16. Vérification de la persistance des données

Un arrêt puis un redémarrage de l'instance EC2 ont été réalisés.

Après le redémarrage :

- L'adresse IP publique de l'instance avait changé.
- L'inventaire Ansible a été actualisé.
- La connexion SSH a été rétablie.
- Les deux conteneurs Docker avaient automatiquement redémarré.
- L'index contenait toujours 14 496 documents.
- Le dashboard et ses trois visualisations étaient toujours disponibles.

| Indicateur | Avant arrêt | Après redémarrage |
|---|---:|---:|
| Documents indexés | 14 496 | 14 496 |
| Shards opérationnels | 1 | 1 |
| Shards en échec | 0 | 0 |
| Visualisations disponibles | 3 | 3 |

Aucun redéploiement Ansible ni aucune réimportation des logs n'a été nécessaire.

Ce test valide la persistance des données dans les conditions de l'arrêt et du redémarrage réalisés.

## 17. Export et restauration du dashboard

Les objets sauvegardés ont été exportés depuis OpenSearch Dashboards.

Fichier :

```text
Exercice_2/aws/opensearch/dashboard-nginx.ndjson
```

L'export contient :

| Objet | Quantité |
|---|---:|
| Index pattern | 1 |
| Visualisations | 3 |
| Dashboard | 1 |
| Total | 5 |
| Références manquantes | 0 |

La validité JSON et la cohérence des références ont été contrôlées avec Python.

### Procédure de restauration prévue

1. Recréer l'infrastructure avec Terraform.
2. Déployer OpenSearch avec Ansible.
3. Recréer l'index avec le mapping fourni.
4. Réimporter les logs Nginx.
5. Accéder à OpenSearch Dashboards.
6. Ouvrir la gestion des objets sauvegardés.
7. Importer le fichier `dashboard-nginx.ndjson`.
8. Sélectionner la période historique appropriée.
9. Vérifier les trois visualisations.

L'export NDJSON ne contient pas les documents Nginx eux-mêmes.

La réimportation complète du dashboard dans une nouvelle infrastructure n'a pas été testée.

## 18. Destruction de l'infrastructure

Afin de préserver les crédits AWS, l'infrastructure a été supprimée après validation du fonctionnement et sauvegarde des objets de visualisation.

### 18.1. Prévisualisation

```bash
terraform -chdir=Exercice_2/aws/terraform plan -destroy
```

Résultat obtenu :

```text
Plan: 0 to add, 0 to change, 5 to destroy.
```

### 18.2. Destruction

```bash
terraform -chdir=Exercice_2/aws/terraform destroy
```

Résultat obtenu :

```text
Destroy complete! Resources: 5 destroyed.
```

### 18.3. Vérification du state

```bash
terraform -chdir=Exercice_2/aws/terraform state list
```

Le state ne contient plus aucune ressource.

### 18.4. Vérifications AWS

Les contrôles réalisés après destruction ont confirmé :

- La résiliation de l'instance EC2.
- La suppression du volume EBS.
- La suppression du groupe de sécurité dédié.
- La suppression de la paire de clés AWS.

Les ressources AWS par défaut n'ont pas été supprimées.

Aucune adresse IP élastique n'a été créée par cette configuration Terraform.

## 19. Gestion des coûts AWS

Le projet a été réalisé en conservant le compte AWS sur son plan gratuit, sans passage volontaire au plan payant.

Les mesures suivantes ont été appliquées :

- Vérification préalable des crédits disponibles.
- Sélection d'un type d'instance éligible selon AWS CLI.
- Arrêt de l'instance pendant une interruption de travail.
- Limitation de la durée d'utilisation.
- Absence de déploiement d'un domaine Amazon OpenSearch Service managé.
- Destruction finale des ressources Terraform.
- Vérification de la suppression du stockage EBS.

L'arrêt d'une instance EC2 interrompt la consommation liée au calcul, mais le stockage EBS conservé peut continuer à consommer des crédits.

Le coût définitif de cette expérimentation n'a pas été établi.

## 20. Résultats obtenus

| Critère | Résultat |
|---|---|
| Provisionnement Terraform | Réussi |
| Déploiement Ansible | Réussi |
| Idempotence Ansible | Vérifiée |
| Déploiement Docker Compose | Réussi |
| Accès via tunnel SSH | Réussi |
| Création de l'index | Réussie |
| Importation des logs | 14 496 documents |
| Exploration des données | Réussie |
| Création des visualisations | 3 visualisations |
| Création du dashboard | Réussie |
| Persistance après redémarrage | Vérifiée |
| Export des objets sauvegardés | 5 objets |
| Références manquantes | 0 |
| Destruction Terraform | 5 ressources supprimées |
| State Terraform final | Vide |

## 21. Limites et perspectives d'amélioration

Cette solution est conçue pour un environnement pédagogique temporaire.

Elle présente les limites suivantes :

- Cluster OpenSearch à nœud unique.
- Absence de haute disponibilité.
- Absence de réplique des données.
- Plugins de sécurité désactivés.
- Absence d'authentification applicative.
- Absence de TLS interne à OpenSearch.
- Importation ponctuelle d'un fichier historique.
- Absence de collecte continue des logs.
- Absence de service Logstash dédié.
- Absence de supervision des métriques système et de tracing distribué.
- Intervalle temporel des histogrammes dépendant des conditions d'affichage.
- Restauration complète du dashboard non testée.

Dans un environnement de production, des améliorations pourraient être envisagées :

- Activation de la sécurité OpenSearch.
- Gestion des utilisateurs et des rôles.
- Chiffrement TLS.
- Déploiement d'un cluster distribué.
- Mise en place de sauvegardes régulières.
- Collecte continue des logs.
- Configuration d'alertes.
- Gestion du cycle de vie des index.
- Supervision des ressources système.

## 22. Conclusion

Cette réalisation a permis de mettre en œuvre une solution de centralisation et d'analyse des logs Nginx sur AWS, en appliquant une démarche DevOps fondée sur l'automatisation et la reproductibilité.

Terraform a permis de gérer le cycle de vie de l'infrastructure.

Ansible a permis d'automatiser la configuration du serveur et le déploiement des services conteneurisés.

OpenSearch et OpenSearch Dashboards ont permis d'indexer, d'explorer et de visualiser les 14 496 logs Nginx.

Les tests d'idempotence, de persistance et de destruction ont complété la validation technique.

Cette implémentation AWS constitue une approche complémentaire à la solution locale Elasticsearch/Kibana et illustre la réutilisation des pratiques Infrastructure as Code et de gestion de configuration mises en œuvre dans l'exercice 1.

## 23. Références documentaires

- OpenClassrooms — Starter-kit DevOps-4091 : https://github.com/OpenClassrooms-Student-Center/DevOps-4091
- AWS : https://docs.aws.amazon.com/
- Terraform : https://developer.hashicorp.com/terraform/docs
- Ansible : https://docs.ansible.com/
- Docker : https://docs.docker.com/
- OpenSearch : https://docs.opensearch.org/
- Python : https://docs.python.org/3/

---

Projet P5 — Expert DevOps

OpenClassrooms — Exercice 2 — Monitoring et logging

Implémentation complémentaire AWS / OpenSearch
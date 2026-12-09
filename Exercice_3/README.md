# Exercice 3 - Mise en place d'un Load Balancer HAProxy

## 1. Présentation

Cet exercice fait partie du Projet 5 de la formation Expert DevOps d'OpenClassrooms.

Il consiste à mettre en place un répartiteur de charge HAProxy devant deux serveurs hébergeant une même application web.

L'objectif est de démontrer la répartition de charge, la détection des pannes applicatives et la continuité du service.

## 2. Choix de l'environnement

Le starter-kit OpenClassrooms propose deux modes de réalisation :

- Mode local avec Docker Compose.
- Mode Cloud avec AWS EC2 et Terraform.

Le mode Cloud AWS a été retenu. Le starter-kit a été conservé avec des adaptations liées à la compatibilité AWS, à la sécurité, à la simplification des accès et à la reprise automatique des applications.

## 3. Objectifs pédagogiques

- Provisionner une infrastructure Cloud.
- Configurer un répartiteur de charge HAProxy.
- Mettre en place l'algorithme Round Robin.
- Configurer des Health Checks HTTP.
- Simuler une panne applicative.
- Vérifier la continuité du service.
- Vérifier la réintégration automatique d'un serveur.
- Maîtriser le cycle de vie des ressources Cloud.

## 4. Technologies utilisées

| Technologie | Rôle |
|---|---|
| AWS EC2 | Hébergement des machines virtuelles |
| EC2 Instance Connect | Accès SSH depuis le navigateur |
| Terraform | Infrastructure as Code |
| Ubuntu 24.04 LTS | Système d'exploitation |
| Docker | Exécution des applications |
| nginxdemos/hello | Application web de démonstration |
| HAProxy | Répartition de charge |
| Round Robin | Distribution des requêtes |
| Health Checks HTTP | Contrôle de disponibilité |
| Git et GitHub | Gestion de versions |

## 5. Architecture

```mermaid
flowchart LR
    Client[Navigateur] -->|HTTP 80| HAProxy[HAProxy - EC2]
    HAProxy -->|HTTP 80| WS0[Webserver 0 - EC2]
    HAProxy -->|HTTP 80| WS1[Webserver 1 - EC2]
    WS0 --> APP0[Docker - nginxdemos/hello]
    WS1 --> APP1[Docker - nginxdemos/hello]
```

L'infrastructure comprend trois instances EC2 de type t3.micro, déployées dans la région AWS eu-north-1, Stockholm.

HAProxy reçoit les requêtes HTTP sur le port 80 et les distribue entre les deux serveurs applicatifs via leurs adresses IP privées.

## 6. Organisation du répertoire

```text
Exercice_3/
├── README.md
└── aws/
    ├── README.md
    ├── main.tf
    ├── install-webserver.sh
    ├── haproxy.cfg
    ├── terraform.tfvars.example
    └── .terraform.lock.hcl
```

## 7. Adaptations du starter-kit

Les modifications apportées à la configuration Terraform sont :

- Adaptation de la région AWS et de l'AMI Ubuntu.
- Déclaration du profil AWS `p5-devops` dans le provider Terraform, sans export manuel.
- Réutilisation de la paire de clés SSH locale `~/.ssh/p5_aws_ed25519`.
- Suppression de la génération automatique de la clé privée TLS et du fichier PEM local.
- Restriction des connexions SSH à l'adresse IPv4 autorisée du poste local et à la plage régionale EC2 Instance Connect.

La connexion depuis la console AWS s'effectue avec EC2 Instance Connect, en utilisant l'utilisateur `ubuntu`. La connexion SSH locale reste possible avec la clé habituelle. Le profil AWS et la paire de clés doivent être disponibles au préalable.

Le script d'installation des applications a été adapté pour permettre le redémarrage automatique du conteneur :

```bash
sudo docker run -d --restart unless-stopped -p 80:80 nginxdemos/hello
```

L'architecture initiale, les provisioners Terraform et la configuration manuelle de HAProxy sont conservés. Aucun playbook Ansible ni modèle HAProxy dynamique n'a été ajouté.

## 8. Configuration HAProxy

La configuration repose sur :

- Un frontend HTTP écoutant sur le port 80.
- Un backend regroupant les deux serveurs applicatifs.
- L'algorithme Round Robin.
- Des contrôles de disponibilité HTTP.

### Paramètres des Health Checks

| Paramètre | Valeur |
|---|---|
| Méthode HTTP | GET / |
| Code HTTP attendu | 200 |
| Intervalle de contrôle | 2 secondes |
| Timeout de contrôle | 2 secondes |
| Seuil d'échecs | 3 |
| Seuil de rétablissement | 2 |

Ces paramètres permettent de retirer automatiquement un serveur indisponible et de le réintégrer lorsqu'il redevient opérationnel.

## 9. Résultats des tests

Les résultats chiffrés suivants proviennent du déploiement initial.

### Fonctionnement normal

| Indicateur | Résultat |
|---|---:|
| Requêtes HTTP | 10 |
| Réponses du serveur 0 | 5 |
| Réponses du serveur 1 | 5 |
| Erreurs observées | 0 |

La répartition Round Robin a été validée.

### Simulation d'une panne

Le conteneur Docker du serveur 0 a été arrêté manuellement. HAProxy a détecté son indisponibilité et l'a retiré automatiquement de la répartition de charge.

| Serveur | État | Contrôle |
|---|---|---|
| Webserver 0 | DOWN | L4CON |
| Webserver 1 | UP | L7OK |

### Continuité du service

Après la détection de la panne, neuf réponses HTTP réussies ont été observées avant l'interruption manuelle du test. Toutes provenaient du serveur encore disponible.

| Indicateur | Résultat |
|---|---:|
| Réponses réussies | 9 |
| Réponses du serveur 0 | 0 |
| Réponses du serveur 1 | 9 |
| Erreurs observées | 0 |

### Rétablissement du serveur

Après redémarrage du conteneur arrêté, HAProxy a détecté automatiquement le retour du serveur. Les deux serveurs sont repassés à l'état UP sans redémarrage manuel du service HAProxy.

Un nouveau test de dix requêtes a confirmé le retour à une répartition équilibrée de cinq réponses par serveur.

### Simplification des accès et persistance (9 décembre 2026)

Le redéploiement a permis de vérifier la connexion depuis la console AWS sur HAProxy, puis sur les deux Webservers selon le retour de test. La récupération du fichier HAProxy avec la clé SSH habituelle a également été effectuée.

Après arrêt et redémarrage des Webservers, les trois instances ont retrouvé leurs contrôles AWS à 3/3. La reprise applicative sans intervention manuelle a été confirmée lors du test navigateur, selon le retour de test. Aucun nouveau comptage détaillé des requêtes ni nouveau test de panne chiffré n'a été fourni.

La politique `unless-stopped` permet le redémarrage automatique des conteneurs avec Docker, sauf s'ils ont été explicitement arrêtés. Les adresses IP privées principales restent inchangées lors d'un arrêt/redémarrage ordinaire des instances, contrairement aux adresses IP publiques qui peuvent changer.

## 10. Livrable principal

Le livrable demandé est le fichier :

[Configuration HAProxy - haproxy.cfg](aws/haproxy.cfg)

L'intégrité du fichier initial avait été vérifiée par comparaison des empreintes SHA-256 locale et distante.

Le fichier a été récupéré à nouveau lors du redéploiement du 9 décembre 2026 avec les adresses privées 172.31.41.167 et 172.31.36.101. La nouvelle comparaison SHA-256 a confirmé que les fichiers local et distant sont identiques.

Les adresses IP privées devront être actualisées manuellement lors d'une destruction suivie d'un nouveau provisionnement.

## 11. Gestion des ressources AWS

Sept ressources avaient été créées puis détruites lors du déploiement initial. Les vérifications finales de cet environnement avaient confirmé l'absence de ressources Terraform restantes et d'instances EC2 actives.

La configuration simplifiée comprend désormais cinq ressources Terraform : trois instances EC2, un groupe de sécurité et une paire de clés AWS.

Pour un environnement vide, le résultat attendu est :

```text
Plan: 5 to add, 0 to change, 0 to destroy.
```

Le plan de migration de l'ancien environnement vers la configuration simplifiée indiquait :

```text
Plan: 4 to add, 1 to change, 6 to destroy.
```

Les trois instances ont été remplacées. Après les tests, supprimer le nouvel environnement avec `terraform destroy`, sans export de variable AWS.

Résultat attendu :

```text
Destroy complete! Resources: 5 destroyed.
```

La destruction de ce nouvel environnement a été réalisée avec succès : cinq ressources supprimées. La clé SSH habituelle locale doit être conservée pour les autres exercices.

Cette démarche permet de maîtriser la consommation des crédits AWS. Le coût définitif reste à confirmer.

## 12. Sécurité

Les mesures suivantes ont été appliquées :

- Restriction des connexions SSH à l'adresse IPv4 autorisée et à la plage EC2 Instance Connect de Stockholm.
- Utilisation des permissions IAM nécessaires pour EC2 Instance Connect.
- Réutilisation et protection de la clé privée locale, sans génération de nouvelle clé privée par Terraform.
- Protection des fichiers d'état Terraform et de leurs sauvegardes.
- Exclusion des fichiers sensibles du dépôt Git.
- Utilisation des adresses IP privées entre HAProxy et les serveurs applicatifs.
- Suppression des ressources après utilisation.

Cette configuration reste destinée à un environnement pédagogique.

## 13. Limites techniques

- HAProxy constitue un point unique de défaillance.
- L'infrastructure utilise une seule zone de disponibilité.
- Les communications HTTP ne sont pas chiffrées.
- Les serveurs applicatifs sont directement accessibles sur le port 80.
- Aucun test de forte charge n'a été réalisé.
- Les délais de basculement n'ont pas été chronométrés.
- Plusieurs configurations de Health Checks n'ont pas été comparées expérimentalement.
- La continuité du service a été vérifiée après détection de la panne, et non pendant toute la période de transition.
- La configuration HAProxy reste manuelle lors d'un nouveau provisionnement.
- L'adresse IPv4 autorisée pour le SSH local doit être actualisée si elle change.
- Aucun nouveau test de panne chiffré n'a été documenté après la simplification.

## 14. Documentation technique

Le guide complet de déploiement, de configuration, de validation et de destruction est disponible ici :

[Documentation technique AWS](aws/README.md)

Les captures de preuve sont conservées localement dans le répertoire `preuves/exercice_3` du projet.

## 15. Compétences mobilisées

- Infrastructure as Code.
- Administration Linux.
- Cloud Computing.
- Conteneurisation.
- Load Balancing.
- Résilience applicative.
- Diagnostic des indisponibilités.
- Sécurisation des accès.
- Gestion du cycle de vie des infrastructures.
- Documentation technique.

## 16. Conclusion

L'exercice a permis de démontrer le fonctionnement d'un répartiteur de charge HAProxy devant deux serveurs applicatifs hébergés sur AWS.

La répartition Round Robin, les contrôles de disponibilité, la détection d'une panne et la réintégration automatique du serveur ont été validés lors des tests initiaux. La continuité du service après détection de la panne a également été démontrée.

Le redéploiement du 9 décembre 2026 a simplifié les accès AWS et SSH ainsi que la reprise des applications après redémarrage, tout en conservant la configuration manuelle de HAProxy.

Le livrable principal a été actualisé. L'environnement initial a été intégralement détruit ; la destruction du nouvel environnement a également été confirmée par Terraform.

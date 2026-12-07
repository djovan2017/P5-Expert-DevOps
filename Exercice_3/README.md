# Exercice 3 - Mise en place d'un Load Balancer HAProxy

## 1. Présentation

Cet exercice fait partie du Projet 5 de la formation
Expert DevOps d'OpenClassrooms.

Il consiste à mettre en place un répartiteur de charge
HAProxy devant deux serveurs hébergeant une même application web.

L'objectif est de démontrer la répartition de charge,
la détection des pannes applicatives et la continuité du service.

## 2. Choix de l'environnement

Le starter-kit OpenClassrooms propose deux modes de réalisation :

- Mode local avec Docker Compose.
- Mode Cloud avec AWS EC2 et Terraform.

Le mode Cloud AWS a été retenu pour cet exercice.

Le starter-kit a été conservé avec des adaptations minimales
liées à la compatibilité AWS et à la sécurité des accès SSH.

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

L'infrastructure comprend trois instances EC2 de type t3.micro,
déployées dans la région AWS eu-north-1, Stockholm.

HAProxy reçoit les requêtes HTTP sur le port 80 et les distribue
entre les deux serveurs applicatifs via leurs adresses IP privées.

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

- Adaptation de la région AWS.
- Adaptation de l'AMI Ubuntu.
- Restriction des connexions SSH à une adresse IPv4 autorisée.
- Correction du format de la clé SSH locale.

Le script d'installation des applications a été conservé.

Aucun playbook Ansible supplémentaire n'a été ajouté.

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

Ces paramètres permettent de retirer automatiquement
un serveur indisponible et de le réintégrer lorsqu'il
redevient opérationnel.

## 9. Résultats des tests

### Fonctionnement normal

| Indicateur | Résultat |
|---|---:|
| Requêtes HTTP | 10 |
| Réponses du serveur 0 | 5 |
| Réponses du serveur 1 | 5 |
| Erreurs observées | 0 |

La répartition Round Robin a été validée.

### Simulation d'une panne

Le conteneur Docker du serveur 0 a été arrêté manuellement.

HAProxy a détecté son indisponibilité et l'a retiré
automatiquement de la répartition de charge.

| Serveur | État | Contrôle |
|---|---|---|
| Webserver 0 | DOWN | L4CON |
| Webserver 1 | UP | L7OK |

### Continuité du service

Après la détection de la panne, neuf réponses HTTP réussies
ont été observées avant l'interruption manuelle du test.

Toutes provenaient du serveur encore disponible.

| Indicateur | Résultat |
|---|---:|
| Réponses réussies | 9 |
| Réponses du serveur 0 | 0 |
| Réponses du serveur 1 | 9 |
| Erreurs observées | 0 |

### Rétablissement du serveur

Après redémarrage du conteneur arrêté, HAProxy a détecté
automatiquement le retour du serveur.

Les deux serveurs sont repassés à l'état UP sans redémarrage
manuel du service HAProxy.

Un nouveau test de dix requêtes a confirmé le retour
à une répartition équilibrée de cinq réponses par serveur.

## 10. Livrable principal

Le livrable demandé est le fichier :

[Configuration HAProxy - haproxy.cfg](aws/haproxy.cfg)

Ce fichier correspond à la configuration réellement utilisée
et validée pendant l'exercice.

Son intégrité a été vérifiée par comparaison des empreintes
SHA-256 locale et distante.

Empreinte SHA-256 :

```text
e17e4e9b2da9e424fb1345f74be36db5671b0035c1c2eabacd8317cc8bd08ce9
```

Les adresses IP privées présentes dans ce fichier correspondent
au déploiement réalisé.

Elles devront être actualisées lors d'un nouveau provisionnement.

## 11. Gestion des ressources AWS

Sept ressources ont été créées avec Terraform.

```text
Apply complete! Resources: 7 added, 0 changed, 0 destroyed.
```

Après validation de l'exercice, toutes les ressources
Terraform ont été détruites.

```text
Destroy complete! Resources: 7 destroyed.
```

Les vérifications finales ont confirmé l'absence de ressources
Terraform restantes et d'instances EC2 actives.

Cette démarche permet de maîtriser la consommation
des crédits AWS.

Le coût définitif de l'exercice reste à confirmer.

## 12. Sécurité

Les mesures suivantes ont été appliquées :

- Restriction des connexions SSH.
- Protection des fichiers de clés privées.
- Protection des fichiers d'état Terraform.
- Exclusion des fichiers sensibles du dépôt Git.
- Utilisation des adresses IP privées entre HAProxy
  et les serveurs applicatifs.
- Suppression des ressources après utilisation.

Cette configuration reste destinée à un environnement pédagogique.

## 13. Limites techniques

- HAProxy constitue un point unique de défaillance.
- L'infrastructure utilise une seule zone de disponibilité.
- Les communications HTTP ne sont pas chiffrées.
- Les serveurs applicatifs sont directement accessibles
  sur le port 80.
- Aucun test de forte charge n'a été réalisé.
- Les délais de basculement n'ont pas été chronométrés.
- Plusieurs configurations de Health Checks n'ont pas été
  comparées expérimentalement.
- La continuité du service a été vérifiée après détection
  de la panne, et non pendant toute la période de transition.
- La correction finale du format de clé SSH a été validée
  localement, mais n'a pas été retestée sur AWS.

## 14. Documentation technique

Le guide complet de déploiement, de configuration,
de validation et de destruction est disponible ici :

[Documentation technique AWS](aws/README.md)

Les captures de preuve sont conservées localement
dans le répertoire preuves/exercice_3 du projet.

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

L'exercice a permis de démontrer le fonctionnement
d'un répartiteur de charge HAProxy devant deux serveurs
applicatifs hébergés sur AWS.

La répartition Round Robin, les contrôles de disponibilité,
la détection d'une panne et la réintégration automatique
du serveur ont été validés.

La continuité du service après détection de la panne
a également été démontrée.

Le livrable principal a été récupéré et vérifié,
puis l'infrastructure AWS a été intégralement détruite.
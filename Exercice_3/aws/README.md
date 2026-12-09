# Exercice 3 - Option AWS - Load Balancer HAProxy

## 1. Présentation

Cet exercice s'inscrit dans le Projet 5 de la formation Expert DevOps
d'OpenClassrooms.

L'objectif est de mettre en place un répartiteur de charge HAProxy
devant deux serveurs hébergeant une même application web.

La solution repose sur :

- AWS EC2 pour l'hébergement des machines virtuelles ;
- Terraform pour le provisionnement de l'infrastructure ;
- Docker pour l'exécution des applications web ;
- Nginx Demo Hello pour les serveurs applicatifs ;
- HAProxy pour la répartition de charge ;
- Round Robin pour la distribution des requêtes ;
- Health Checks HTTP pour la détection des indisponibilités.

Le mode AWS du starter-kit OpenClassrooms a été retenu.

## 2. Objectifs pédagogiques

- Provisionner une infrastructure Cloud avec Terraform.
- Configurer un Load Balancer HAProxy.
- Distribuer les requêtes HTTP entre deux serveurs.
- Mettre en place des contrôles de disponibilité.
- Simuler une panne applicative.
- Vérifier la continuité du service.
- Vérifier la réintégration automatique d'un serveur.
- Détruire les ressources Cloud après utilisation.

## 3. Architecture globale

```mermaid
---
title: Architecture globale
---
flowchart LR;
    browser[Navigateur]-- HTTP TCP/80 -->haproxy[VM OpenClassrooms-P5-HAProxy];
    haproxy-- HTTP TCP/80 -->webserver1[VM OpenClassrooms-P5-Webserver-0];
    haproxy-- HTTP TCP/80 -->webserver2[VM OpenClassrooms-P5-Webserver-1];
```

### Infrastructure AWS

| Composant | Configuration |
|---|---|
| Région AWS | eu-north-1 - Stockholm |
| Nombre d'instances EC2 | 3 |
| Type d'instance | t3.micro |
| Système d'exploitation | Ubuntu Server 24.04 LTS |
| Architecture processeur | x86_64 |
| Load Balancer | HAProxy 2.8.30 |
| Application | nginxdemos/hello |
| Algorithme | Round Robin |
| Protocole applicatif | HTTP |
| Port HTTP | 80 |
| Port SSH | 22 |
| Provisionnement | Terraform |

Les communications entre HAProxy et les serveurs applicatifs
utilisent les adresses IP privées des instances EC2.

## 4. Organisation des fichiers

```text
aws/
├── README.md
├── main.tf
├── install-webserver.sh
├── haproxy.cfg
├── terraform.tfvars.example
└── .terraform.lock.hcl
```

| Fichier | Description |
|---|---|
| main.tf | Définition de l'infrastructure AWS |
| install-webserver.sh | Installation de Docker et lancement de l'application |
| haproxy.cfg | Configuration HAProxy testée pendant l'exercice |
| terraform.tfvars.example | Exemple de variable pour sécuriser SSH |
| .terraform.lock.hcl | Verrouillage des versions des providers |
| README.md | Documentation technique |

Le fichier haproxy.cfg constitue le livrable principal de l'exercice.

## 5. Adaptations du starter-kit

Le starter-kit OpenClassrooms a été conservé autant que possible.

| Élément | Modification |
|---|---|
| Région AWS | us-east-1 remplacée par eu-north-1 |
| AMI | Ubuntu 24.04 LTS dans Stockholm |
| Profil AWS | p5-devops déclaré dans le provider Terraform |
| SSH local | Adresse IPv4 autorisée et clé habituelle p5_aws_ed25519 |
| SSH navigateur | EC2 Instance Connect, plage régionale autorisée |
| Docker | Politique de redémarrage unless-stopped |

La génération de clé TLS et du fichier PEM local a été supprimée.
Terraform importe uniquement la clé publique existante dans AWS et utilise
la clé privée locale pour ses provisioners SSH. La clé privée habituelle
n'est pas créée ni supprimée par Terraform.

Le premier déploiement utilisait une clé générée dont le format avait nécessité
une correction. Cette méthode est désormais remplacée par la clé habituelle.

Le script install-webserver.sh lance désormais le conteneur avec :

```bash
sudo docker run -d --restart unless-stopped -p 80:80 nginxdemos/hello
```

L'architecture à trois instances, les provisioners Terraform et la configuration
manuelle de HAProxy sont conservés. Ansible n'est pas utilisé. Aucun modèle
HAProxy dynamique n'est nécessaire pour cet exercice.

## 6. Prérequis

- Un compte AWS actif.
- Des autorisations de création de ressources EC2.
- Une région AWS autorisée.
- AWS CLI.
- Terraform.
- Un client SSH.
- curl.
- Une connexion Internet.
- Un navigateur web.

Vérifier les outils :

```bash
aws --version
terraform version
ssh -V
curl --version
```

## 7. Authentification AWS

Depuis le poste local :

```bash
cd ~/Formation_Expert_devops/Projet_5/Exercice_3/aws
aws sts get-caller-identity --profile p5-devops
```

Le profil p5-devops doit être configuré au préalable (si nécessaire,
`aws configure --profile p5-devops`). Le provider AWS de main.tf utilise :

```hcl
provider "aws" {
  region  = "eu-north-1"
  profile = "p5-devops"
}
```

Aucun export de variable AWS n'est nécessaire. Les identifiants doivent rester
hors du dépôt Git. Éviter les variables d'identification AWS concurrentes.

Vérifier la présence de la clé SSH habituelle :

```bash
ls -l ~/.ssh/p5_aws_ed25519 ~/.ssh/p5_aws_ed25519.pub
```

Si la paire n'existe pas, la créer avec `ssh-keygen -t ed25519 -f ~/.ssh/p5_aws_ed25519`.
Ne jamais écraser une clé existante. La clé privée doit être protégée (mode 600)
et utilisable par le provisioner Terraform.

Avant le provisionnement, vérifier les crédits, les autorisations du compte
et la disponibilité des ressources dans la région eu-north-1.

## 8. Configuration de la sécurité SSH

Le groupe de sécurité autorise :

- SSH sur le port 22 depuis une adresse IPv4 autorisée ;
- SSH sur le port 22 depuis la plage EC2 Instance Connect Stockholm (13.48.4.200/30, vérifiée le 9 décembre 2026) ;
- HTTP sur le port 80 depuis Internet ;
- les communications sortantes IPv4.

Créer le fichier local terraform.tfvars :

```bash
printf 'ssh_allowed_cidr = "%s/32"\n' \
  "$(curl -fsS https://checkip.amazonaws.com)" \
  > terraform.tfvars
```

Vérifier que l'adresse obtenue correspond à l'adresse IPv4
publique du poste de travail.

Protéger le fichier :

```bash
chmod 600 terraform.tfvars
```

Le fichier terraform.tfvars.example contient une adresse
réservée à la documentation.

Le véritable fichier terraform.tfvars est exclu du dépôt Git.

La plage EC2 Instance Connect doit être revérifiée si AWS la modifie.
La connexion navigateur nécessite également une IP publique, le logiciel
EC2 Instance Connect sur Ubuntu et les permissions IAM appropriées, notamment
`ec2-instance-connect:SendSSHPublicKey`.
Si l'adresse publique du poste local change, actualiser terraform.tfvars
et appliquer la modification du groupe de sécurité avant le SSH local.

## 9. Provisionnement de l'infrastructure

Initialiser Terraform :

```bash
terraform init
```

Vérifier le formatage :

```bash
terraform fmt -check
```

Valider la configuration :

```bash
terraform validate
```

Préparer le plan :

```bash
terraform plan -out=tfplan
```

Résultat attendu pour un environnement vide :

```text
Plan: 5 to add, 0 to change, 0 to destroy.
```

Après vérification du plan, lancer le provisionnement :

```bash
terraform apply tfplan
```

Résultat attendu pour un environnement vide :

```text
Apply complete! Resources: 5 added, 0 changed, 0 destroyed.
```

### Ressources Terraform

| Ressource | Quantité |
|---|---:|
| Instances EC2 | 3 |
| Groupe de sécurité | 1 |
| Paire de clés AWS | 1 |
| Total | 5 |

Afficher les informations d'accès :

```bash
terraform output
```

Afficher uniquement les informations nécessaires :

```bash
terraform output haproxy_http
terraform output haproxy_ssh
terraform output webserver_ssh
terraform output webserver_private_ips
terraform output webserver_http
```

Ne pas publier les fichiers d'état ou les plans Terraform,
car ils peuvent contenir des informations sensibles.

Lors de la migration de la version initiale, le plan a indiqué 4 créations,
1 modification et 6 suppressions. Les trois instances ont été remplacées
avec la nouvelle paire de clés. Les anciens disques système sont supprimés.

## 10. Vérification des serveurs applicatifs

Identifier les adresses publiques et privées des instances :

```bash
aws ec2 describe-instances \
  --profile p5-devops \
  --region eu-north-1 \
  --filters "Name=instance-state-name,Values=running" \
  --query 'Reservations[].Instances[].{Name:Tags[?Key==`Name`]|[0].Value,PrivateIP:PrivateIpAddress,PublicIP:PublicIpAddress}' \
  --output table
```

Identifier les trois instances de l'exercice :

- OpenClassrooms-P5-HAProxy
- OpenClassrooms-P5-Webserver-0
- OpenClassrooms-P5-Webserver-1

Vérifier chaque serveur applicatif :

```bash
curl -I --max-time 10 http://<IP_PUBLIQUE_WEBSERVER_0>
curl -I --max-time 10 http://<IP_PUBLIQUE_WEBSERVER_1>
```

Résultat attendu :

```text
HTTP/1.1 200 OK
```

Ouvrir également les deux applications dans un navigateur.

L'application nginxdemos/hello affiche notamment :

- Server address ;
- Server name ;
- Date ;
- URI.

Les deux conteneurs peuvent présenter la même adresse Docker
interne, car ils utilisent des réseaux Docker distincts sur
des machines EC2 différentes.

Le champ Server name permet de distinguer les deux applications.

## 11. Configuration de HAProxy

### Connexion depuis la console AWS

Dans EC2, région Stockholm, sélectionner OpenClassrooms-P5-HAProxy,
cliquer sur **Se connecter**, choisir **EC2 Instance Connect**, utiliser
l'adresse IP publique et l'utilisateur ubuntu, puis cliquer sur **Se connecter**.
Le terminal s'ouvre dans le navigateur sans clé locale ni export de variable.
La même procédure s'applique aux deux Webservers.

### Connexion SSH locale (alternative)

Afficher la commande de connexion :

```bash
terraform output haproxy_ssh
```

Se connecter en SSH avec la commande proposée par Terraform.

Vérifier l'empreinte de la clé d'hôte avant de l'accepter.

Vérifier la version de HAProxy :

```bash
haproxy -v
```

Vérifier le service :

```bash
sudo systemctl status haproxy --no-pager
```

Depuis le poste local, récupérer les IP privées avec `terraform output webserver_private_ips`.

Depuis HAProxy, vérifier la communication avec les deux
serveurs applicatifs :

```bash
curl -I --max-time 10 http://<IP_PRIVEE_WEBSERVER_0>
curl -I --max-time 10 http://<IP_PRIVEE_WEBSERVER_1>
```

Sauvegarder la configuration initiale :

```bash
sudo cp -p /etc/haproxy/haproxy.cfg \
  /etc/haproxy/haproxy.cfg.bak
```

Modifier la configuration :

```bash
sudo nano /etc/haproxy/haproxy.cfg
```

Conserver les sections global et defaults existantes.

Ajouter les sections frontend et backend suivantes en
remplaçant les adresses IP par celles du nouveau déploiement :

```haproxy
frontend http_front
    bind *:80
    mode http
    default_backend webservers

backend webservers
    mode http
    balance roundrobin

    option httpchk GET /
    http-check expect status 200
    timeout check 2s

    server webserver0 <IP_PRIVEE_WEBSERVER_0>:80 check inter 2s fall 3 rise 2
    server webserver1 <IP_PRIVEE_WEBSERVER_1>:80 check inter 2s fall 3 rise 2
```

Les adresses entre chevrons sont des valeurs à remplacer.

Le fichier haproxy.cfg fourni dans ce dépôt contient les
adresses privées réellement utilisées pendant l'exercice.

Ces adresses ne doivent pas être réutilisées automatiquement
lors d'un nouveau provisionnement.

### Validation de la configuration

```bash
sudo haproxy -c -f /etc/haproxy/haproxy.cfg
```

Résultat attendu :

```text
Configuration file is valid
```

Redémarrer HAProxy :

```bash
sudo systemctl restart haproxy
```

Vérifier son fonctionnement :

```bash
sudo systemctl status haproxy --no-pager
sudo ss -ltnp 'sport = :80'
```

HAProxy doit être actif et écouter sur le port 80.

## 12. Validation du Round Robin

Depuis le poste local, afficher l'adresse du Load Balancer :

```bash
terraform output haproxy_http
```

Ouvrir cette adresse dans un navigateur et actualiser la page
plusieurs fois.

Le champ Server name doit alterner entre les deux applications.

Pour effectuer un contrôle depuis le terminal :

```bash
for i in $(seq 1 10); do
    printf "Requete %02d : " "$i"
    curl -fsS --max-time 10 http://<IP_PUBLIQUE_HAPROXY>/ \
      | grep -oE '<ID_CONTENEUR_0>|<ID_CONTENEUR_1>'
    sleep 1
done
```

Remplacer les adresses et identifiants par les valeurs
du déploiement en cours.

### Résultats obtenus lors du déploiement initial

| Indicateur | Résultat |
|---|---:|
| Requêtes envoyées | 10 |
| Réponses du serveur 0 | 5 |
| Réponses du serveur 1 | 5 |
| Répartition | 50 % / 50 % |
| Erreurs observées | 0 |

L'alternance entre les deux serveurs a été vérifiée.

## 13. Configuration des Health Checks

Les contrôles HTTP permettent de vérifier que les applications
répondent correctement aux requêtes.

| Paramètre | Valeur | Description |
|---|---|---|
| option httpchk | GET / | Requête HTTP de contrôle |
| http-check expect | status 200 | Code HTTP attendu |
| timeout check | 2s | Délai de contrôle configuré |
| inter | 2s | Intervalle entre les contrôles |
| fall | 3 | Échecs consécutifs avant passage DOWN |
| rise | 2 | Succès consécutifs avant retour UP |

Ces valeurs ont été choisies pour obtenir une détection
relativement rapide tout en évitant de retirer un serveur
après un seul échec ponctuel.

### Consultation des statistiques HAProxy

Sur le serveur HAProxy, vérifier la présence de socat :

```bash
command -v socat
```

Si nécessaire :

```bash
sudo apt-get update
sudo apt-get install -y socat
```

Consulter les états des serveurs via le socket d'administration :

```bash
echo "show stat" \
  | sudo socat - UNIX-CONNECT:/run/haproxy/admin.sock \
  | awk -F, '$1=="webservers" && $2 ~ /^webserver[01]$/ {
      printf "Serveur: %s | Etat: %s | Controle: %s | Code HTTP: %s\n", $2, $18, $37, $38
  }'
```

Résultat obtenu lorsque les deux serveurs sont disponibles :

```text
Serveur: webserver0 | Etat: UP | Controle: L7OK | Code HTTP: 200
Serveur: webserver1 | Etat: UP | Controle: L7OK | Code HTTP: 200
```

## 14. Simulation d'une panne applicative

Se connecter au serveur Webserver-0 via EC2 Instance Connect ou SSH local.

Identifier le conteneur :

```bash
sudo docker ps
```

Arrêter uniquement le conteneur applicatif :

```bash
sudo docker stop <ID_CONTENEUR_0>
```

Vérifier son arrêt :

```bash
sudo docker ps -a
```

Depuis HAProxy, consulter de nouveau les statistiques.

Résultat observé lors du test initial, après détection de la panne :

| Serveur | État | Contrôle | Code HTTP |
|---|---|---|---|
| webserver0 | DOWN | L4CON | Non disponible |
| webserver1 | UP | L7OK | 200 |

HAProxy a automatiquement retiré le serveur indisponible
de la répartition de charge.

## 15. Vérification de la continuité du service

Depuis le poste local, envoyer plusieurs requêtes HTTP
vers le Load Balancer.

Lors du test initial, pendant l'indisponibilité du serveur 0, toutes les réponses
observées provenaient du serveur 1.

| Indicateur | Résultat observé |
|---|---:|
| Réponses réussies | 9 |
| Réponses du serveur 0 | 0 |
| Réponses du serveur 1 | 9 |
| Erreurs observées | 0 |

Le test a été interrompu manuellement après neuf réponses.

La continuité du service a été démontrée après la détection
de la panne par HAProxy.

Ce résultat ne garantit pas l'absence d'erreurs pendant
la période transitoire de détection.

## 16. Réintégration automatique du serveur

Sur Webserver-0, redémarrer le conteneur :

```bash
sudo docker start <ID_CONTENEUR_0>
```

Vérifier son fonctionnement :

```bash
sudo docker ps
```

Consulter de nouveau les statistiques HAProxy.

Résultat obtenu :

```text
Serveur: webserver0 | Etat: UP | Controle: L7OK | Code HTTP: 200
Serveur: webserver1 | Etat: UP | Controle: L7OK | Code HTTP: 200
```

Relancer le test de dix requêtes HTTP.

| Indicateur | Résultat |
|---|---:|
| Requêtes envoyées | 10 |
| Réponses du serveur 0 | 5 |
| Réponses du serveur 1 | 5 |
| Erreurs observées | 0 |

Le serveur a été automatiquement réintégré sans
redémarrage manuel du service HAProxy.

### Persistance après arrêt et redémarrage EC2

Arrêter puis redémarrer les Webservers depuis la console AWS, sans les terminer.
Attendre leur démarrage et vérifier le Load Balancer dans le navigateur.
Docker doit démarrer avec Ubuntu et relancer les conteneurs grâce à
`unless-stopped`, sauf si ceux-ci ont été explicitement arrêtés auparavant.
Dans ce dernier cas, les redémarrer avec `sudo docker start <ID_CONTENEUR>`.

Les IP publiques peuvent changer, mais les IP privées principales sont
conservées lors d'un arrêt/redémarrage ordinaire. HAProxy ne nécessite donc
pas de nouvelle configuration. Si HAProxy lui-même est arrêté puis redémarré,
utiliser sa nouvelle IP publique. Les outputs Terraform peuvent être anciens
jusqu'à une actualisation de l'état ; consulter la console AWS pour les IP courantes.

La reprise après redémarrage des Webservers a été confirmée par le retour
utilisateur lors du redéploiement du 9 décembre 2026. Les trois contrôles AWS
étaient réussis pour chaque instance. Aucun nouveau comptage de dix requêtes
n'a été fourni pour ce redéploiement.

## 17. Récupération du livrable

Depuis le poste local, récupérer la configuration réellement
utilisée sur le serveur HAProxy :

```bash
scp -i ~/.ssh/p5_aws_ed25519 \
  -o IdentitiesOnly=yes \
  ubuntu@<IP_PUBLIQUE_HAPROXY>:/etc/haproxy/haproxy.cfg \
  ./haproxy.cfg
```

Cette commande utilise le chemin de clé prévu par la
configuration Terraform corrigée.

Utiliser l’adresse publique actuelle de HAProxy, visible dans la console AWS.

Vérifier l'intégrité du fichier local :

```bash
sha256sum haproxy.cfg
```

Comparer avec le fichier distant :

```bash
ssh -i ~/.ssh/p5_aws_ed25519 \
  -o IdentitiesOnly=yes \
  ubuntu@<IP_PUBLIQUE_HAPROXY> \
  'sha256sum /etc/haproxy/haproxy.cfg'
```

Les deux empreintes SHA-256 doivent être identiques.

L'empreinte du fichier initial avait été vérifiée avant la destruction du
premier environnement. Le fichier a été récupéré à nouveau le 9 décembre
avec les IP privées 172.31.41.167 et 172.31.36.101. La nouvelle comparaison
SHA-256 a confirmé que les fichiers local et distant sont identiques.

## 18. Commandes utiles

### Informations d'accès

```bash
terraform output
```

### Validation HAProxy

```bash
sudo haproxy -c -f /etc/haproxy/haproxy.cfg
```

### Redémarrage HAProxy

```bash
sudo systemctl restart haproxy
```

### État du service

```bash
sudo systemctl status haproxy --no-pager
```

### Consultation des journaux

```bash
sudo journalctl -u haproxy -f
```

### Consultation des conteneurs

```bash
sudo docker ps -a
```

## 19. Destruction de l'infrastructure AWS

Attention : les ressources AWS peuvent consommer des crédits
ou générer des frais selon le type de compte utilisé.

Toujours supprimer les ressources après les démonstrations.

Depuis le poste local :

```bash
terraform plan -destroy
```

Résultat attendu :

```text
Plan: 0 to add, 0 to change, 5 to destroy.
```

Détruire l'infrastructure :

```bash
terraform destroy
```

Résultat attendu :

```text
Destroy complete! Resources: 5 destroyed.
```

Vérifier l'état Terraform :

```bash
terraform state list
```

Aucune ressource ne doit être affichée.

Vérifier également dans la console AWS :

- les instances EC2 ;
- les volumes EBS ;
- les adresses IP élastiques ;
- les groupes de sécurité créés pour l'exercice ;
- les paires de clés.

### État final attendu pour les ressources de cet exercice

| Ressource | Quantité restante |
|---|---:|
| Ressources Terraform de l'exercice | 0 |
| Instances EC2 actives | 0 |
| Volumes EBS | 0 |
| Adresses IP élastiques | 0 |
| Paires de clés AWS de cet exercice | 0 |

Les sept ressources du déploiement initial ont été détruites.
La destruction du nouvel environnement a été réalisée avec succès. Terraform a confirmé la suppression des cinq ressources.
La clé SSH habituelle locale doit être conservée pour les autres exercices.

Le coût définitif de l'exercice reste à confirmer dans
la facturation AWS.

## 20. Sécurité du dépôt Git

Les éléments suivants sont exclus de Git :

- fichiers terraform.tfstate ;
- sauvegardes terraform.tfstate.backup ;
- fichiers terraform.tfvars réels ;
- plans Terraform ;
- répertoire .terraform ;
- clés privées SSH ;
- fichiers de sauvegarde ;
- captures de preuve locales.

Les fichiers d'état Terraform peuvent contenir des clés
privées et d'autres informations sensibles.

Protéger les fichiers d'état et leurs sauvegardes avec des permissions 600.
Les anciennes sauvegardes peuvent encore contenir la clé générée initialement.

Le fichier terraform.tfvars.example peut être publié,
car il ne contient aucune adresse personnelle réelle.

## 21. Synthèse des résultats

Les tests fonctionnels chiffrés ci-dessous proviennent du déploiement initial.

| Test | Résultat |
|---|---|
| Provisionnement Terraform | Réussi |
| Installation des applications Docker | Réussie |
| Disponibilité HTTP des deux applications | Validée |
| Installation HAProxy | Réussie |
| Validation syntaxique HAProxy | Réussie |
| Écoute HTTP sur le port 80 | Validée |
| Répartition Round Robin | Validée |
| Health Checks HTTP | Validés |
| Détection d'une panne applicative | Validée |
| Continuité après détection | Validée |
| Réintégration automatique | Validée |
| Retour à la répartition Round Robin | Validé |
| Intégrité du livrable | Validée |
| Destruction des ressources AWS | Validée |
| Correction finale Terraform | Validation locale et remplacement des instances confirmés |
| EC2 Instance Connect | HAProxy confirmé par capture, Webservers selon retour utilisateur |
| Reprise automatique après redémarrage | Confirmée selon retour utilisateur |
| Livrable actualisé | Récupéré, IP vérifiées et intégrité SHA-256 validée |
| Destruction du nouvel environnement | Validée : 5 ressources détruites |

## 22. Limites et améliorations possibles

Cette infrastructure est destinée à un exercice pédagogique.

Elle ne constitue pas une architecture de production complète.

Les principales limites sont :

- HAProxy constitue un point unique de défaillance.
- Les trois instances ont été déployées dans une même
  zone de disponibilité.
- Les communications HTTP ne sont pas chiffrées.
- Les serveurs applicatifs sont également accessibles
  directement sur le port 80.
- Les adresses privées doivent être actualisées après
  chaque nouveau provisionnement.
- L'image applicative Docker n'est pas verrouillée
  sur une version précise.
- Aucun test de performance sous forte charge n'a été réalisé.
- Les délais réels de détection et de réintégration
  n'ont pas été chronométrés.
- Plusieurs combinaisons de paramètres Health Checks
  n'ont pas été comparées expérimentalement.
- La configuration manuelle de HAProxy est volontairement conservée.
- Le nouveau déploiement n'a pas fait l'objet d'un nouveau test de panne chiffré documenté.

Des améliorations possibles seraient :

- la redondance du Load Balancer ;
- une architecture multi-AZ ;
- l'utilisation de HTTPS ;
- la séparation des groupes de sécurité ;
- l'automatisation de la configuration HAProxy ;
- la réalisation de tests de charge ;
- la mesure des temps de basculement.

Ces améliorations ne font pas partie de la réalisation
actuelle, afin de conserver le périmètre du starter-kit.

## 23. Conclusion

L'exercice a permis de mettre en place un répartiteur de charge
HAProxy devant deux applications web hébergées sur AWS.

La répartition Round Robin, la détection d'une panne,
la continuité du service après détection et la réintégration
automatique du serveur ont été démontrées.

Le fichier haproxy.cfg initial a été récupéré et son intégrité vérifiée.
Le déploiement du 9 décembre a simplifié les accès et la reprise des applications.
Le livrable a été actualisé avec les nouvelles IP privées.
L'environnement initial a été détruit ; le nouvel environnement doit encore
être supprimé après les dernières vérifications afin de préserver les crédits.

## 24. Références techniques

- Starter-kit OpenClassrooms : DevOps-4091
- Documentation officielle HAProxy
- Documentation HAProxy Configuration Manual
- Documentation HAProxy Health Checks
- Documentation Terraform
- Documentation AWS EC2
- Documentation Docker
- Image Docker nginxdemos/hello

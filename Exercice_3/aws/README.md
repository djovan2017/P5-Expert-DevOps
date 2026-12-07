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

Les adaptations apportées à main.tf sont limitées aux besoins
de compatibilité et de sécurité de l'environnement utilisé.

| Élément | Modification |
|---|---|
| Région AWS | us-east-1 remplacée par eu-north-1 |
| AMI | Ubuntu 24.04 LTS disponible dans la région Stockholm |
| Accès SSH | Restriction à une adresse IPv4 autorisée |
| Clé SSH locale | Utilisation du format OpenSSH |

Le script install-webserver.sh a été conservé sans modification.

L'architecture initiale à trois instances EC2 et les mécanismes
de provisionnement Terraform ont également été conservés.

Ansible n'est pas utilisé dans cet exercice.

### Correction du format de clé SSH

Lors du premier déploiement, la clé privée générée au format PEM
n'était pas reconnue par le client OpenSSH.

Une clé au format OpenSSH a été extraite depuis Terraform pour
permettre les connexions SSH pendant l'exercice.

La correction définitive suivante a ensuite été apportée au bloc
local_sensitive_file :

```hcl
content = tls_private_key.my_ssh_key.private_key_openssh
```

Les blocs connection utilisés par Terraform conservent
private_key_pem, car le provisionnement distant fonctionnait.

Cette correction finale a été validée avec terraform validate,
mais n'a pas fait l'objet d'un nouveau déploiement AWS.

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

Se positionner dans le répertoire de travail :

```bash
cd ~/Formation_Expert_devops/Projet_5/Exercice_3/aws
```

Utiliser le profil AWS CLI configuré pour le projet :

```bash
export AWS_PROFILE=p5-devops
```

Vérifier l'identité AWS :

```bash
aws sts get-caller-identity
```

Le profil p5-devops doit être configuré au préalable.

Les identifiants AWS ne doivent jamais être enregistrés dans
le dépôt Git.

Avant le provisionnement, vérifier les crédits disponibles,
les restrictions du compte et la disponibilité des ressources
dans la région eu-north-1.

## 8. Configuration de la sécurité SSH

Le groupe de sécurité autorise :

- SSH sur le port 22 depuis une adresse IPv4 autorisée ;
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
Plan: 7 to add, 0 to change, 0 to destroy.
```

Après vérification du plan, lancer le provisionnement :

```bash
terraform apply tfplan
```

Résultat obtenu pendant l'exercice :

```text
Apply complete! Resources: 7 added, 0 changed, 0 destroyed.
```

### Ressources Terraform

| Ressource | Quantité |
|---|---:|
| Instances EC2 | 3 |
| Groupe de sécurité | 1 |
| Clé privée TLS | 1 |
| Paire de clés AWS | 1 |
| Fichier de clé privée locale | 1 |
| Total | 7 |

Afficher les informations d'accès :

```bash
terraform output
```

Afficher uniquement les informations nécessaires :

```bash
terraform output haproxy_http
terraform output haproxy_ssh
terraform output webserver_ssh
```

Ne pas publier les fichiers d'état ou les plans Terraform,
car ils peuvent contenir des informations sensibles.

## 10. Vérification des serveurs applicatifs

Identifier les adresses publiques et privées des instances :

```bash
aws ec2 describe-instances \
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

### Résultats obtenus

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

Se connecter en SSH au serveur Webserver-0.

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

Résultat observé après détection de la panne :

| Serveur | État | Contrôle | Code HTTP |
|---|---|---|---|
| webserver0 | DOWN | L4CON | Non disponible |
| webserver1 | UP | L7OK | 200 |

HAProxy a automatiquement retiré le serveur indisponible
de la répartition de charge.

## 15. Vérification de la continuité du service

Depuis le poste local, envoyer plusieurs requêtes HTTP
vers le Load Balancer.

Pendant l'indisponibilité du serveur 0, toutes les réponses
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

## 17. Récupération du livrable

Depuis le poste local, récupérer la configuration réellement
utilisée sur le serveur HAProxy :

```bash
scp -i ~/.ssh/aws_openclassrooms_edo_p5.pem \
  -o IdentitiesOnly=yes \
  ubuntu@<IP_PUBLIQUE_HAPROXY>:/etc/haproxy/haproxy.cfg \
  ./haproxy.cfg
```

Cette commande utilise le chemin de clé prévu par la
configuration Terraform corrigée.

Pendant le déploiement initial, une clé de remplacement
au format OpenSSH a été utilisée.

Vérifier l'intégrité du fichier local :

```bash
sha256sum haproxy.cfg
```

Comparer avec le fichier distant :

```bash
ssh -i ~/.ssh/aws_openclassrooms_edo_p5.pem \
  -o IdentitiesOnly=yes \
  ubuntu@<IP_PUBLIQUE_HAPROXY> \
  'sha256sum /etc/haproxy/haproxy.cfg'
```

Les deux empreintes SHA-256 doivent être identiques.

Empreinte obtenue pendant l'exercice :

```text
e17e4e9b2da9e424fb1345f74be36db5671b0035c1c2eabacd8317cc8bd08ce9
```

L'intégrité du livrable a été vérifiée avant la destruction
de l'infrastructure.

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
export AWS_PROFILE=p5-devops
terraform plan -destroy
```

Résultat attendu :

```text
Plan: 0 to add, 0 to change, 7 to destroy.
```

Détruire l'infrastructure :

```bash
terraform destroy
```

Résultat obtenu :

```text
Destroy complete! Resources: 7 destroyed.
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

### État final constaté

| Ressource | Quantité restante |
|---|---:|
| Ressources Terraform de l'exercice | 0 |
| Instances EC2 actives | 0 |
| Volumes EBS | 0 |
| Adresses IP élastiques | 0 |
| Paires de clés AWS | 0 |

Les sept ressources Terraform ont été détruites.

Les copies manuelles de la clé SSH de l'exercice ont
également été supprimées du poste local.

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

Les permissions des fichiers d'état locaux ont été
restreintes à 600.

Le fichier terraform.tfvars.example peut être publié,
car il ne contient aucune adresse personnelle réelle.

## 21. Synthèse des résultats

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
| Correction finale Terraform | Validée localement |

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
- La correction finale du format de clé SSH n'a pas été
  retestée sur une nouvelle infrastructure AWS.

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

Le fichier haproxy.cfg a été récupéré et son intégrité vérifiée.

L'infrastructure AWS a ensuite été intégralement détruite
afin de préserver les crédits disponibles.

## 24. Références techniques

- Starter-kit OpenClassrooms : DevOps-4091
- Documentation officielle HAProxy
- Documentation HAProxy Configuration Manual
- Documentation HAProxy Health Checks
- Documentation Terraform
- Documentation AWS EC2
- Documentation Docker
- Image Docker nginxdemos/hello
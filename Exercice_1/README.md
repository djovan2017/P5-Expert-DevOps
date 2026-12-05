# Projet 5 – Expert DevOps

## Exercice 1 – Automatisation du provisionnement et du déploiement sur AWS

### 1. Présentation du projet

Ce projet, réalisé dans le cadre de la formation Expert DevOps d'OpenClassrooms, a pour objectif d'automatiser le provisionnement d'une infrastructure cloud et le déploiement d'une application Angular.

Terraform permet de provisionner l'infrastructure AWS, tandis qu'Ansible assure la configuration du serveur et le déploiement de l'application avec Nginx.

### 2. Technologies utilisées

| Technologie | Version utilisée | Fonction |
|---|---|---|
| Terraform | 1.17.2 | Infrastructure as Code |
| AWS CLI | 2.41.0 | Administration AWS |
| Ansible Core | 2.16.3 | Gestion de configuration |
| Ubuntu | 24.04 LTS | Système d'exploitation |
| AWS EC2 | t3.micro | Serveur cloud |
| Nginx | 1.24.0 | Serveur web |
| Angular | Application précompilée | Application web |
| Git | — | Gestion de versions |

### 3. Architecture de la solution

```text
Poste de travail local
        |
        | Terraform / API AWS
        v
Infrastructure AWS
        |
        v
Instance EC2 - Ubuntu 24.04
        ^
        | SSH / Ansible
        |
Poste de travail local

Navigateur --> HTTP (80) --> Nginx --> Application Angular
```

L'infrastructure est déployée dans la région AWS `eu-north-1` (Stockholm).

Terraform assure le provisionnement des ressources AWS. Ansible intervient ensuite pour configurer l'instance EC2 et déployer l'application Angular sur le serveur web Nginx.

### 4. Structure du projet

```text
Projet_5/
├── .gitignore
├── README.md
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
└── preuves/
    ├── exercice_1/
    └── exercice_2/
```

Le dossier `Exercice_1/aws/` regroupe l'ensemble des fichiers nécessaires au provisionnement de l'infrastructure AWS et au déploiement de l'application.

Les fichiers sensibles et les captures d'écran sont conservés localement et exclus du dépôt Git.

### 5. Prérequis

- Un compte AWS actif.
- Un utilisateur ou rôle IAM disposant des autorisations nécessaires.
- AWS CLI installé.
- Terraform installé.
- Ansible installé.
- Git installé.
- Une connexion Internet.

Vérifier la disponibilité des outils :

```bash
aws --version
terraform version
ansible --version
git --version
```

Les commandes présentées dans cette documentation supposent que le dépôt du projet est disponible sur le poste de travail local.

### 6. Configuration AWS

Configurer le profil AWS utilisé par Terraform :

```bash
aws configure --profile p5-devops
```

Renseigner les identifiants AWS, la région `eu-north-1` et le format de sortie `json`.

Vérifier l'authentification :

```bash
aws sts get-caller-identity --profile p5-devops
```

Les identifiants AWS ne doivent jamais être enregistrés dans le dépôt Git.

### 7. Configuration SSH

Créer une paire de clés SSH si elle n'existe pas déjà :

```bash
ssh-keygen -t ed25519 -f ~/.ssh/p5_aws_ed25519
```

La clé publique sera importée dans AWS par Terraform.

La clé privée reste exclusivement sur le poste local et ne doit jamais être publiée dans le dépôt Git.

### 8. Provisionnement avec Terraform

Depuis la racine du projet `Projet_5/`, se placer dans le répertoire Terraform :

```bash
cd Exercice_1/aws/terraform
```

Créer le fichier de variables local s'il n'existe pas déjà :

```bash
cp terraform.tfvars.example terraform.tfvars
```

Modifier `terraform.tfvars` en remplaçant l'adresse d'exemple par sa propre adresse IPv4 publique, suivie du suffixe `/32`.

Initialiser et valider Terraform :

```bash
terraform init
terraform fmt
terraform validate
```

Prévisualiser puis créer l'infrastructure :

```bash
terraform plan
terraform apply
```

La création de ressources AWS peut entraîner une consommation des crédits disponibles ou des frais selon l'offre AWS utilisée.

Terraform provisionne les ressources suivantes :

- Une instance EC2 Ubuntu 24.04 de type t3.micro.
- Une paire de clés SSH AWS.
- Un groupe de sécurité.
- Trois règles de sécurité entrantes.
- Une règle de sécurité sortante.

Soit un total de sept ressources gérées par Terraform.

Afficher les ressources provisionnées :

```bash
terraform state list
```

Afficher les informations de sortie :

```bash
terraform output
```

Récupérer l'adresse IP publique :

```bash
terraform output -raw public_ip
```

Cette adresse IP sera utilisée pour configurer l'inventaire Ansible.

### 9. Configuration de l'inventaire Ansible

Depuis le répertoire Terraform, se placer dans le répertoire Ansible :

```bash
cd ../ansible
```

Modifier le fichier `hosts` en remplaçant l'adresse IP fictive par l'adresse IP publique obtenue avec Terraform.

Vérifier l'inventaire :

```bash
ansible-inventory -i hosts --graph
```

Résultat attendu :

```text
@all:
  |--@ungrouped:
  |--@webservers:
  |  |--my-vm
```

Vérifier l'empreinte SSH du serveur auprès d'AWS avant d'accepter sa clé d'hôte.

Tester la connectivité :

```bash
ansible all -i hosts -m ping
```

Résultat attendu :

```text
my-vm | SUCCESS => {
    "changed": false,
    "ping": "pong"
}
```

### 10. Déploiement avec Ansible

Vérifier la syntaxe du playbook :

```bash
ansible-playbook -i hosts deploy.yml --syntax-check
```

Exécuter le déploiement :

```bash
ansible-playbook -i hosts deploy.yml
```

Le playbook automatise les opérations suivantes :

- Mise à jour du cache APT.
- Installation de Nginx.
- Création du répertoire de l'application.
- Déploiement des fichiers Angular.
- Configuration de Nginx.
- Activation du site Angular.
- Désactivation du site Nginx par défaut.
- Vérification de la configuration Nginx.
- Démarrage et activation du service.
- Redémarrage de Nginx via un handler en cas de modification de sa configuration.

### 11. Vérification du déploiement

Accéder à l'application depuis un navigateur en utilisant l'adresse IP publique de l'instance EC2 sur le port HTTP 80.

```text
http://<adresse-ip-publique>
```

Depuis le répertoire Ansible, vérifier également la réponse HTTP avec :

```bash
curl -I "http://$(terraform -chdir=../terraform output -raw public_ip)"
```

Résultat attendu :

```text
HTTP/1.1 200 OK
```

L'application Angular doit être accessible et correctement affichée dans le navigateur.

### 12. Test d'idempotence

Exécuter une deuxième fois le playbook :

```bash
ansible-playbook -i hosts deploy.yml
```

Résultats obtenus lors des tests du 25 novembre 2026 :

| Indicateur | Première exécution | Deuxième exécution |
|---|---:|---:|
| ok | 11 | 10 |
| changed | 8 | 0 |
| unreachable | 0 | 0 |
| failed | 0 | 0 |
| Redémarrage Nginx | Oui | Non |

Ces résultats démontrent l'idempotence du playbook dans les conditions testées.

Lors de la deuxième exécution, aucune modification supplémentaire n'est nécessaire puisque le serveur se trouve déjà dans l'état souhaité.

### 13. Sécurité

Les mesures suivantes ont été mises en place :

- Restriction de l'accès SSH direct à une adresse IPv4 autorisée.
- Règle SSH dédiée à EC2 Instance Connect.
- Authentification SSH par clé.
- Utilisation d'un profil AWS CLI.
- Exclusion des fichiers sensibles via `.gitignore`.
- Vérification de la configuration Nginx avant son redémarrage.

Les fichiers suivants ne doivent notamment pas être publiés dans le dépôt Git :

- `terraform.tfvars`
- `terraform.tfstate`
- `terraform.tfstate.backup`
- Le répertoire `.terraform/`
- Les clés SSH privées.
- Les identifiants AWS.

Le fichier `.terraform.lock.hcl` est conservé dans le dépôt afin de garantir la sélection reproductible des versions des providers Terraform.

Le port HTTP 80 est accessible publiquement pour permettre la consultation de l'application.

L'utilisation de HTTPS n'entre pas dans le périmètre de cet exercice pédagogique.

### 14. Destruction de l'infrastructure

Afin d'éviter une consommation inutile des crédits AWS, détruire l'infrastructure après utilisation.

Depuis le répertoire Ansible, revenir dans le répertoire Terraform :

```bash
cd ../terraform
```

Prévisualiser la destruction :

```bash
terraform plan -destroy
```

Détruire les ressources :

```bash
terraform destroy
```

Vérifier l'absence de ressources dans l'état Terraform :

```bash
terraform state list
```

Lors de la réalisation de l'exercice, Terraform a confirmé la destruction des sept ressources provisionnées :

```text
Destroy complete! Resources: 7 destroyed.
```

L'absence de ressources a également été vérifiée dans la console AWS.

L'infrastructure n'est donc plus active à l'issue de cet exercice.

### 15. Résultats obtenus

#### 15.1. Validation de la réalisation

| Objectif | Résultat |
|---|---|
| Provisionnement Terraform | Validé |
| Création de l'instance EC2 | Validée |
| Connectivité SSH et Ansible | Validée |
| Installation de Nginx | Validée |
| Déploiement automatique de l'application Angular | Validé |
| Accessibilité de l'application depuis un navigateur | Validée |
| Réponse HTTP 200 | Validée |
| Idempotence Ansible | Validée |
| Destruction des ressources Terraform | Validée |

#### 15.2. Validation après réorganisation du projet

Le 5 décembre 2026, les dossiers Terraform et Ansible ont été déplacés dans `Exercice_1/aws/` afin de distinguer les exercices et leurs environnements de déploiement.

Les configurations ont été vérifiées après cette réorganisation, sans recréer de ressources AWS.

Depuis la racine du projet, validation de Terraform :

```bash
terraform -chdir=Exercice_1/aws/terraform validate
```

Résultat obtenu :

```text
Success! The configuration is valid.
```

Vérification de l'état Terraform :

```bash
terraform -chdir=Exercice_1/aws/terraform state list
```

Aucune ressource n'est enregistrée dans l'état Terraform.

Validation d'Ansible :

```bash
cd Exercice_1/aws/ansible
ansible-playbook -i hosts deploy.yml --syntax-check
ansible-inventory -i hosts --graph
```

Résultats obtenus :

```text
playbook: deploy.yml
```

```text
@all:
  |--@ungrouped:
  |--@webservers:
  |  |--my-vm
```

Ces vérifications confirment que la configuration Terraform est valide, que la syntaxe du playbook Ansible est correcte et que l'inventaire est reconnu après le déplacement des dossiers.

Aucun nouveau déploiement complet n'a été effectué après cette réorganisation.

#### 15.3. Captures d'écran

Les captures d'écran de réalisation sont conservées localement dans le dossier `preuves/exercice_1/`, à la racine du projet.

Elles illustrent notamment :

- Le provisionnement de l'infrastructure avec Terraform.
- L'instance EC2 dans la console AWS.
- Les ressources gérées par Terraform.
- La configuration de l'inventaire Ansible.
- Le test de connectivité Ansible.
- La validation syntaxique du playbook.
- Le déploiement de l'application.
- Le test d'idempotence.
- La réponse HTTP 200.
- L'affichage de l'application Angular.
- La destruction de l'infrastructure AWS.

Les captures d'écran sont exclues du dépôt Git par le fichier `.gitignore` et conservées séparément pour la présentation du projet.

### 16. Conclusion

Ce projet met en pratique les principes fondamentaux du DevOps :

- Infrastructure as Code.
- Automatisation du provisionnement.
- Gestion de configuration.
- Automatisation du déploiement applicatif.
- Reproductibilité.
- Idempotence.
- Gestion du cycle de vie des ressources cloud.

L'association de Terraform et d'Ansible permet d'automatiser le cycle de vie de l'infrastructure, depuis sa création jusqu'à sa destruction.

L'ensemble des objectifs techniques de l'exercice 1 a été réalisé et testé avec succès.

L'application Angular utilisée est fournie par OpenClassrooms dans le dépôt `OpenClassrooms-Student-Center/DevOps-4091`.
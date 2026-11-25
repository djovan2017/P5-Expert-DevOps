# Projet 5 – Expert DevOps

## Exercice 1 – Automatisation du provisionnement et du déploiement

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

### 4. Structure du projet

```text
Projet_5/
├── .gitignore
├── README.md
├── terraform/
│   ├── .terraform.lock.hcl
│   ├── main.tf
│   ├── variables.tf
│   ├── outputs.tf
│   └── terraform.tfvars.example
└── ansible/
    ├── hosts
    ├── deploy.yml
    ├── files/
    │   └── nginx.conf
    └── app/
        └── olympic-games-starter/
```

### 5. Prérequis

- Un compte AWS actif.
- Un utilisateur ou rôle IAM disposant des autorisations nécessaires.
- AWS CLI installé.
- Terraform installé.
- Ansible installé.
- Git installé.
- Une connexion Internet.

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

### 7. Configuration SSH

Créer une paire de clés SSH si elle n'existe pas déjà :

```bash
ssh-keygen -t ed25519 -f ~/.ssh/p5_aws_ed25519
```

La clé publique sera importée dans AWS par Terraform. La clé privée reste exclusivement sur le poste local.

### 8. Provisionnement avec Terraform

Se placer dans le répertoire Terraform :

```bash
cd terraform
```

Créer le fichier de variables local :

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

Terraform provisionne les ressources suivantes :

- Une instance EC2 Ubuntu 24.04 de type t3.micro.
- Une paire de clés SSH AWS.
- Un groupe de sécurité.
- Trois règles de sécurité entrantes.
- Une règle de sécurité sortante.

Récupérer l'adresse IP publique :

```bash
terraform output -raw public_ip
```

### 9. Configuration de l'inventaire Ansible

Se placer dans le répertoire Ansible :

```bash
cd ../ansible
```

Modifier le fichier `hosts` en remplaçant l'adresse IP fictive par l'adresse IP publique obtenue avec Terraform.

Vérifier l'inventaire :

```bash
ansible-inventory -i hosts --graph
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
ansible-playbook -i hosts --syntax-check deploy.yml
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

Vérifier également la réponse HTTP avec :

```bash
curl -I "http://$(terraform -chdir=../terraform output -raw public_ip)"
```

Résultat attendu :

```text
HTTP/1.1 200 OK
```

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

### 13. Sécurité

Les mesures suivantes ont été mises en place :

- Restriction de l'accès SSH direct à une adresse IPv4 autorisée.
- Règle SSH dédiée à EC2 Instance Connect.
- Authentification SSH par clé.
- Utilisation d'un profil AWS CLI.
- Exclusion des fichiers sensibles via `.gitignore`.
- Vérification de la configuration Nginx avant son redémarrage.

Le port HTTP 80 est accessible publiquement pour permettre la consultation de l'application.

L'utilisation de HTTPS n'entre pas dans le périmètre de cet exercice pédagogique.

### 14. Destruction de l'infrastructure

Afin d'éviter une consommation inutile des crédits AWS, détruire l'infrastructure après utilisation :

```bash
cd ../terraform
terraform plan -destroy
terraform destroy
```

Vérifier l'absence de ressources dans l'état Terraform :

```bash
terraform state list
```

Lors de la réalisation de l'exercice, Terraform a confirmé la destruction des sept ressources provisionnées.

### 15. Résultats obtenus

- Provisionnement Terraform réussi.
- Connectivité Ansible validée.
- Déploiement automatique de Nginx et Angular réussi.
- Application accessible depuis un navigateur.
- Réponse HTTP 200.
- Idempotence Ansible validée.
- Destruction complète des ressources gérées par Terraform.

Les captures d'écran de réalisation sont conservées localement dans le dossier `preuves/exercice_1/`.

### 16. Conclusion

Ce projet met en pratique les principes fondamentaux du DevOps : Infrastructure as Code, automatisation, gestion de configuration, reproductibilité et idempotence.

L'association de Terraform et d'Ansible permet d'automatiser le cycle de vie de l'infrastructure, depuis sa création jusqu'à sa destruction.

L'application Angular utilisée est fournie par OpenClassrooms dans le dépôt `OpenClassrooms-Student-Center/DevOps-4091`.

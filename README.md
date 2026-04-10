# 🏗️ Atom Project — Infrastructure as Code

> Production-grade AWS infrastructure provisioning with **Terraform** and automated server configuration with **Ansible**, powering a full CI pipeline for a Java web application.

---

## 📋 Table of Contents

- [Overview](#overview)
- [Architecture](#architecture)
- [Tech Stack](#tech-stack)
- [Project Structure](#project-structure)
- [Best Practices](#best-practices)
- [Terraform — Infrastructure Provisioning](#terraform--infrastructure-provisioning)
- [Ansible — Configuration Management](#ansible--configuration-management)
- [Prerequisites](#prerequisites)
- [Getting Started](#getting-started)
- [Security](#security)

---

## Overview

This repository contains the **Infrastructure as Code (IaC)** layer of the Atom Project — a multi-repo DevOps project that demonstrates end-to-end infrastructure provisioning, configuration management, and CI for a Java-based web application.

| Component                      | Repository                                                                                                |
| ------------------------------ | --------------------------------------------------------------------------------------------------------- |
| **Infrastructure (this repo)** | `atom-project-infra` — Terraform + Ansible                                                                |
| **Application**                | [`atom-project-app`](https://github.com/Shadab909/atom-project-app) — Java/Maven web app with Jenkinsfile |

### What This Repo Does

1. **Provisions AWS infrastructure** — EC2 instances, Security Groups, Key Pairs, and an ECR repository using Terraform with reusable modules.
2. **Configures servers automatically** — Installs and configures Jenkins, SonarQube, Docker, Nginx, PostgreSQL, and AWS CLI using Ansible roles.
3. **Enables a CI pipeline** — The provisioned infrastructure supports automated build → test → code analysis → containerize → push-to-ECR workflows via Jenkins.

---

## Architecture

```
┌─────────────────────────────────────────────────────────────────────┐
│                          AWS Cloud (us-east-1)                      │
│                                                                     │
│  ┌──────────────────────┐       ┌──────────────────────────────┐    │
│  │   EC2: Jenkins        │       │   EC2: SonarQube             │    │
│  │   (t2.small)          │       │   (t2.medium)                │    │
│  │                       │       │                              │    │
│  │  ┌─────────────────┐  │       │  ┌────────────────────────┐  │    │
│  │  │ Jenkins CI       │  │ :9000 │  │ Nginx (Reverse Proxy)  │  │    │
│  │  │ Docker Engine    │──┼───────┼─▶│ SonarQube 9.9 LTS      │  │    │
│  │  │ AWS CLI v2       │  │       │  │ PostgreSQL (Backend)   │  │    │
│  │  │ Maven 3 + JDK 17 │  │       │  │ OpenJDK 17             │  │    │
│  │  └─────────────────┘  │       │  └────────────────────────┘  │    │
│  │                       │       │                              │    │
│  │  SG: ssh(22), 8080    │       │  SG: ssh(22), 80, 9000*     │    │
│  └──────────┬───────────┘       └──────────────────────────────┘    │
│             │                                                       │
│             │  Docker push                                          │
│             ▼                                                       │
│  ┌──────────────────────┐                                           │
│  │   ECR Repository      │                                           │
│  │   (atomecrrepo)       │                                           │
│  └──────────────────────┘                                           │
│                                                                     │
└─────────────────────────────────────────────────────────────────────┘

* SonarQube port 9000 is restricted to Jenkins SG only (SG-to-SG reference)
```

---

## Tech Stack

| Category             | Tool                    | Purpose                                      |
| -------------------- | ----------------------- | -------------------------------------------- |
| **IaC**              | Terraform               | AWS resource provisioning                    |
| **Config Mgmt**      | Ansible                 | Server configuration & software installation |
| **Cloud**            | AWS (EC2, ECR, VPC, SG) | Compute, container registry & networking     |
| **CI Server**        | Jenkins                 | Build & deployment automation                |
| **Code Quality**     | SonarQube 9.9 LTS       | Static code analysis                         |
| **Database**         | PostgreSQL              | SonarQube backend                            |
| **Reverse Proxy**    | Nginx                   | SonarQube HTTP frontend                      |
| **Containerization** | Docker                  | Application packaging                        |
| **Build Tool**       | Maven 3                 | Java project builds                          |
| **Runtime**          | OpenJDK 17              | Java runtime                                 |
| **Secrets**          | Ansible Vault           | Encrypted credential management              |

---

## Project Structure

```
atom-project-infra/
│
├── terraform/                          # Infrastructure provisioning
│   ├── provider.tf                     # AWS provider configuration
│   ├── main.tf                         # Root module — orchestrates all resources
│   ├── variables.tf                    # Input variable declarations
│   ├── terraform.tfvars                # Variable values (gitignored)
│   ├── outputs.tf                      # Instance IPs & ECR URL outputs
│   └── modules/                        # Reusable Terraform modules
│       ├── ec2/                        # EC2 instance module
│       │   ├── main.tf                 #   Resource definition with root block device
│       │   ├── variables.tf            #   Inputs: AMI, instance type, volume config
│       │   └── outputs.tf              #   Outputs: public & private IPs
│       └── security_group/             # Security group module
│           ├── main.tf                 #   SG + dynamic ingress/egress rules
│           ├── variables.tf            #   Inputs: flexible rule maps with optional fields
│           └── outputs.tf              #   Output: security group ID
│
├── ansible/                            # Configuration management
│   ├── ansible.cfg                     # Ansible settings (inventory, SSH key, vault)
│   ├── inventory/
│   │   ├── aws_ec2.yml                 # Dynamic inventory via amazon.aws.aws_ec2 plugin
│   │   └── group_vars/
│   │       └── sonarqube.yml           # SonarQube-specific variables
│   ├── playbooks/
│   │   ├── jenkins.yml                 # Jenkins server playbook (4 roles)
│   │   └── sonarqube.yml               # SonarQube server playbook (2 roles + vault)
│   ├── roles/
│   │   ├── common/                     # Shared: apt update, OpenJDK 17, ACL
│   │   ├── jenkins/                    # Jenkins: GPG key, apt repo, install, systemd
│   │   ├── docker/                     # Docker CE: GPG key, apt repo, engine, compose
│   │   ├── aws_cli/                    # AWS CLI v2: download, install, verify
│   │   └── sonarqube/                  # SonarQube full stack
│   │       ├── tasks/
│   │       │   ├── main.yml            #   Orchestrator — imports all sub-tasks
│   │       │   ├── sysctl.yml          #   Kernel tuning (vm.max_map_count, limits.conf)
│   │       │   ├── postgres.yml        #   PostgreSQL: install, create DB & user, grant privs
│   │       │   ├── sonar_install.yml   #   SonarQube: download, extract, user, systemd service
│   │       │   └── nginx.yml           #   Nginx: reverse proxy, UFW rules
│   │       ├── handlers/
│   │       │   └── main.yml            #   Restart handlers for SonarQube, Nginx, systemd
│   │       └── templates/
│   │           ├── sonar.properties.j2 #   SonarQube config (DB connection, JVM opts)
│   │           ├── sonarqube.service.j2#   Systemd unit file
│   │           └── nginx_sonar.conf.j2 #   Nginx reverse proxy vhost
│   └── vault/
│       └── secrets.yml                 # Encrypted secrets (Ansible Vault) — gitignored
│
├── .secrets/                           # SSH keys & AWS credentials — gitignored
├── .gitignore                          # Excludes secrets, state files, vault
└── README.md
```

---

## Best Practices

### Terraform

- **Modular Design** — Reusable `ec2` and `security_group` modules to avoid code duplication and enable consistent resource creation.
- **Dynamic Ingress/Egress Rules** — Security group module uses `for_each` with flexible `map(object(...))` variables using `optional()` types, eliminating boilerplate.
- **Security Group Cross-Referencing** — SonarQube's port 9000 is only accessible from the Jenkins security group (`referenced_security_group_id`), not open to the internet — following the principle of least privilege.
- **Sensitive Values Externalized** — `terraform.tfvars` is `.gitignored`; no secrets are committed.
- **State File Protection** — `.tfstate` and `.tfstate.backup` files are excluded from version control.
- **Configurable Root Block Device** — EC2 module supports custom volume size, type (`gp3`), and termination behavior through variables with sensible defaults.
- **Consistent Tagging** — All resources are tagged with `Name` and `Project` for cost tracking and resource identification.

### Ansible

- **Role-Based Architecture** — Clean separation into 5 roles (`common`, `jenkins`, `docker`, `aws_cli`, `sonarqube`) following Ansible best practices.
- **Dynamic Inventory** — Uses the `amazon.aws.aws_ec2` plugin to auto-discover EC2 instances by tags — no hardcoded IPs.
- **Idempotent Tasks** — Every task uses idempotent modules (`apt`, `systemd`, `template`, `file`). Download/install tasks are guarded with `stat` checks and `creates` arguments to avoid redundant operations.
- **Ansible Vault for Secrets** — Database passwords and sensitive values are encrypted with Ansible Vault, with the vault password file referenced in `ansible.cfg`.
- **Jinja2 Templates** — SonarQube properties, systemd unit files, and Nginx configs are templated for flexibility.
- **Task Decomposition** — Complex roles (e.g., `sonarqube`) are split into focused task files (`sysctl.yml`, `postgres.yml`, `sonar_install.yml`, `nginx.yml`) imported by `main.yml`.
- **Proper Privilege Escalation** — Uses `become: true` at playbook level, `become_user: postgres` for database operations with ACL package to support non-root privilege escalation.
- **Handler-Driven Restarts** — Service restarts are triggered via handlers, ensuring they only run when configuration actually changes.
- **Correct Kernel Tuning** — Uses `ansible.posix.sysctl` for kernel parameters and `blockinfile` for `/etc/security/limits.conf` with managed markers.

### Security

- **IP-Restricted SSH** — SSH (port 22) is locked down to a specific IP CIDR, not open to `0.0.0.0/0`.
- **SG-to-SG References** — Internal service communication (Jenkins ↔ SonarQube) uses security group cross-references instead of IP-based rules.
- **No Secrets in Git** — `.gitignore` covers `.secrets/`, `vault/`, `terraform.tfvars`, and `.tfstate` files.
- **ED25519 Key Pairs** — Uses modern `ssh-ed25519` keys instead of RSA for stronger security with smaller keys.
- **Nginx as Reverse Proxy** — SonarQube is fronted by Nginx on port 80, keeping the application port (9000) internal.

---

## Terraform — Infrastructure Provisioning

### Resources Created

| Resource             | Name           | Description                                                                                |
| -------------------- | -------------- | ------------------------------------------------------------------------------------------ |
| `aws_key_pair`       | `atom-key`     | ED25519 SSH key pair for EC2 access                                                        |
| `aws_security_group` | `sg_jenkins`   | Jenkins SG — SSH (restricted IP) + port 8080 (public) + 8080 from SonarQube SG             |
| `aws_security_group` | `sg_sonarqube` | SonarQube SG — SSH (restricted IP) + port 80 (restricted IP) + port 9000 (Jenkins SG only) |
| `aws_instance`       | `jenkins`      | t2.small — Jenkins CI server                                                               |
| `aws_instance`       | `sonarqube`    | t2.medium — SonarQube code analysis server                                                 |
| `aws_ecr_repository` | `atomecrrepo`  | Docker container registry for application images                                           |

### Outputs

```hcl
instance_public_ip   # Public IPs of Jenkins & SonarQube instances
instance_private_ip  # Private IPs of Jenkins & SonarQube instances
ecr_repo_url         # ECR repository URL for Docker push
```

### Usage

```bash
cd terraform/

# Initialize Terraform and download providers
terraform init

# Preview the execution plan
terraform plan

# Provision the infrastructure
terraform apply

# Tear down all resources
terraform destroy
```

---

## Ansible — Configuration Management

### Playbooks

| Playbook        | Target Hosts             | Roles Applied                               |
| --------------- | ------------------------ | ------------------------------------------- |
| `jenkins.yml`   | `jenkins` (by EC2 tag)   | `common` → `jenkins` → `docker` → `aws_cli` |
| `sonarqube.yml` | `sonarqube` (by EC2 tag) | `common` → `sonarqube`                      |

### Roles Overview

| Role          | What It Installs/Configures                                                                                                                                              |
| ------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| **common**    | System update, OpenJDK 17, ACL package                                                                                                                                   |
| **jenkins**   | Jenkins LTS (via official apt repo with GPG key), systemd service                                                                                                        |
| **docker**    | Docker CE (Engine, CLI, containerd, Buildx, Compose plugin), adds `jenkins` user to `docker` group                                                                       |
| **aws_cli**   | AWS CLI v2 (binary install from official source), version verification                                                                                                   |
| **sonarqube** | Full stack — kernel tuning, PostgreSQL (DB + user + grants), SonarQube 9.9 LTS (binary install, systemd service, Jinja2 config), Nginx reverse proxy, UFW firewall rules |

### Dynamic Inventory

The project uses the `amazon.aws.aws_ec2` inventory plugin to automatically discover running EC2 instances and group them by their `Name` tag:

```yaml
plugin: amazon.aws.aws_ec2
regions:
  - us-east-1
filters:
  instance-state-name: running
keyed_groups:
  - key: tags.Name
    prefix: ""
    separator: ""
hostnames:
  - dns-name
```

### Usage

```bash
cd ansible/

# Verify dynamic inventory is working
ansible-inventory --graph

# Run Jenkins server setup
ansible-playbook playbooks/jenkins.yml

# Run SonarQube server setup
ansible-playbook playbooks/sonarqube.yml

# Run with verbose output for debugging
ansible-playbook playbooks/jenkins.yml -vvv
```

---

## Prerequisites

| Tool                                                                   | Version | Purpose                       |
| ---------------------------------------------------------------------- | ------- | ----------------------------- |
| [Terraform](https://www.terraform.io/downloads)                        | ≥ 1.0   | Infrastructure provisioning   |
| [Ansible](https://docs.ansible.com/ansible/latest/installation_guide/) | ≥ 2.15  | Server configuration          |
| [AWS CLI](https://aws.amazon.com/cli/)                                 | v2      | AWS authentication            |
| Python                                                                 | ≥ 3.9   | Ansible runtime               |
| `boto3` + `botocore`                                                   | Latest  | Ansible AWS dynamic inventory |

### AWS IAM Permissions Required

The Terraform user requires the following IAM permissions:

- `ec2:*` — EC2 instance and security group management
- `ecr:*` — ECR repository management

---

## Getting Started

### 1. Clone the Repository

```bash
git clone https://github.com/Shadab909/atom-project-infra.git
cd atom-project-infra
```

### 2. Configure Secrets

```bash
# Create terraform.tfvars with your values
cat > terraform/terraform.tfvars << 'EOF'
region                  = "us-east-1"
zone                    = "us-east-1a"
key_name                = "atom-key"
key_pair_public_id      = "<your-ssh-public-key>"
jenkins_instance_type   = "t2.small"
jenkins_ami             = "<ubuntu-ami-id>"
sonarqube_instance_type = "t2.medium"
sonarqube_ami           = "<ubuntu-ami-id>"
my_ipv4_cidr            = "<your-ip>/32"
EOF

# Create Ansible Vault secrets
ansible-vault create ansible/vault/secrets.yml
# Add: sonar_db_password: <your-db-password>

# Place your SSH key pair in .secrets/
mkdir -p .secrets
ssh-keygen -t ed25519 -f .secrets/atom-key -N ""
```

### 3. Provision Infrastructure

```bash
cd terraform
terraform init
terraform plan
terraform apply
```

### 4. Configure Servers

```bash
cd ../ansible

# Verify instances are discovered
ansible-inventory --graph

# Configure Jenkins server
ansible-playbook playbooks/jenkins.yml

# Configure SonarQube server
ansible-playbook playbooks/sonarqube.yml
```

### 5. Access Services

| Service   | URL                               | Notes                                                                     |
| --------- | --------------------------------- | ------------------------------------------------------------------------- |
| Jenkins   | `http://<jenkins-public-ip>:8080` | Initial admin password at `/var/lib/jenkins/secrets/initialAdminPassword` |
| SonarQube | `http://<sonarqube-public-ip>`    | Default credentials: `admin/admin` (via Nginx on port 80)                 |

---

## Security

> ⚠️ **Sensitive files are excluded from version control.** The following are `.gitignored`:

| Path                         | Content                                     |
| ---------------------------- | ------------------------------------------- |
| `.secrets/`                  | SSH key pair, AWS access key CSV            |
| `ansible/vault/`             | Ansible Vault encrypted secrets             |
| `terraform/terraform.tfvars` | Terraform variable values (IPs, AMIs, keys) |
| `terraform/*.tfstate*`       | Terraform state files                       |

---

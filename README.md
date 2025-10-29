# DevOps Assignment: Django + PostgreSQL on AWS with Terraform, Ansible, Docker Swarm, CI/CD

This repository provisions AWS infrastructure (free-tier), configures a Docker Swarm cluster with Ansible,
deploys a Django login/register app with PostgreSQL using a Swarm stack, and automates CI with GitHub Actions.
Use scripts/bootstrap.sh to provision and deploy.

Structure
- terraform/ — EC2 (t2.micro), EIPs, SG, keypair, outputs
- ansible/ — inventory, roles to install Docker & init/join Swarm; deploy stack
- docker/ — Dockerfiles, Postgres init SQL, docker-compose.yml (Swarm)
- django_app/ — Django project implementing login/register/home/logout using table login(username,password)
- ci/ — GitHub Actions workflow (and optional Jenkinsfile)
- scripts/ — bootstrap.sh orchestrates Terraform and Ansible
- selenium/ — Selenium tests for register/login flow

Defaults
- Region: us-east-1, Ubuntu 20.04 LTS, 4 instances: controller, manager, worker-a, worker-b
- Web replicas: 2
- Branch: ITA769

Repo: https://github.com/snehal-katkar/DevOpsAssign12.git

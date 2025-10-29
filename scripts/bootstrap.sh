#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

echo "[1/6] Terraform init+apply"
pushd terraform > /dev/null
terraform init -input=false
terraform apply -auto-approve
CONTROLLER_IP=$(terraform output -raw controller_public_ip)
MANAGER_IP=$(terraform output -raw manager_public_ip)
WORKERA_IP=$(terraform output -raw workera_public_ip)
WORKERB_IP=$(terraform output -raw workerb_public_ip)
popd > /dev/null

echo "[2/6] Generate Ansible inventory"
INVTPL="ansible/inventory.tpl"
INV="ansible/inventory.ini"
sed -e "s/{{ manager_ip }}/${MANAGER_IP}/" -e "s/{{ workera_ip }}/${WORKERA_IP}/" -e "s/{{ workerb_ip }}/${WORKERB_IP}/" "$INVTPL" > "$INV"

echo "[3/6] Copy compose to manager"
scp -i terraform/terraform-key.pem -o StrictHostKeyChecking=no docker/docker-compose.yml ubuntu@${MANAGER_IP}:/home/ubuntu/docker-compose.yml

echo "[4/6] Install Docker via Ansible"
ansible-playbook -i ansible/inventory.ini ansible/install_docker.yml

echo "[5/6] Init/join swarm and deploy"
ansible-playbook -i ansible/inventory.ini ansible/swarm.yml

echo "[6/6] App URL: http://${MANAGER_IP}/"

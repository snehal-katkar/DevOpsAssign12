[manager]
{{ manager_ip }}

[workers]
{{ workera_ip }}
{{ workerb_ip }}

[all:vars]
ansible_user=ubuntu
ansible_ssh_private_key_file=../terraform/terraform-key.pem

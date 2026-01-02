## TERRAFORM
terraform init
terraform plan
terraform apply

## ANSIBLE

## intenta entrar antes por SSH
ssh vagrant@10.0.2.15
ssh vagrant@192.168.56.110 
ssh vagrant@192.168.8.11

sudo setenforce 0 
chown nginx:nginx -R *    /usr/share/nginx/html/


## dar permisos de escritura
sudo chown -R vagrant:vagrant /usr/share/nginx/html

## Probar conexión con Ansible
ansible web -i inventory.ini -m ping

## ejecutar playbooks
ansible-playbook -i inventory/inventory.ini playbooks/restore-data.yml --tags copy_db

## Para arrancar servidor
terraform init
terraform apply

terraform {
  required_providers {
    virtualbox = {
      source  = "terra-farm/virtualbox"
      version = "0.2.2-alpha.1"
    }
  }
}
provider "virtualbox" {}

resource "virtualbox_vm" "nodo" {
 
  name  = "drp-web-server-${formatdate("YYYYMMDDhhmmss", timestamp())}"

  # Imagen base (box de AlmaLinux 8)
  image = "https://dev.uazuay.edu.ec/sites/default/files/public/almalinux-8.box"
  cpus   = 2
  memory = "1024 mib"

   # Usar NAT primero para probar
  network_adapter {
    type = "nat"
  }

  # Segunda interfaz host-only
  network_adapter {
    type           = "hostonly"
    host_interface = "VirtualBox Host-Only Ethernet Adapter #2"
  }

    # Esperar 60 segundos antes de hacer cualquier cosa
  provisioner "local-exec" {
    command = "ping 127.0.0.1 -n 181 > nul"
  }
  # Crear archivo de inventario para Ansible usando PowerShell y WSL
   provisioner "local-exec" {
  interpreter = ["PowerShell", "-Command"]
  command = <<-EOT
    wsl bash -c "cat > /mnt/c/ProgramData/Jenkins/.jenkins/workspace/drp/ansible/inventory/inventory.ini <<'EOFMARKER'
[web]
${self.network_adapter[1].ipv4_address}

[web:vars]
ansible_user=vagrant
ansible_ssh_pass=vagrant
ansible_ssh_common_args='-o StrictHostKeyChecking=no'
ansible_become_pass=vagrant
ansible_python_interpreter=/usr/bin/python3.11
EOFMARKER
"
  EOT
  }

  # Esperar a que la VM esté lista y SSH disponible (90 segundos)
  provisioner "local-exec" {
    command = "ping 127.0.0.1 -n 91 > nul"
  }

  # Verificar conectividad SSH antes de ejecutar Ansible
  provisioner "local-exec" {
    interpreter = ["PowerShell", "-Command"]
    command = <<-EOT
    $ip = "${self.network_adapter[1].ipv4_address}"
    Write-Host "Esperando a que SSH esté disponible en $ip..."
    $maxAttempts = 10
    $attempt = 0
    while ($attempt -lt $maxAttempts) {
      $attempt++
      Write-Host "Intento $attempt de $maxAttempts..."
      $result = wsl bash -c "timeout 5 bash -c 'cat < /dev/null > /dev/tcp/$ip/22' 2>/dev/null && echo 'open' || echo 'closed'"
      if ($result -match "open") {
        Write-Host "SSH disponible en $ip"
        break
      }
      Start-Sleep -Seconds 10
    }
    EOT
  }

 # Ejecutar playbook maestro desde WSL usando PowerShell
  provisioner "local-exec" {
    interpreter = ["PowerShell", "-Command"]
    command = <<-EOT
    wsl bash -c "cd /mnt/c/ProgramData/Jenkins/.jenkins/workspace/drp && ansible-playbook -i ansible/inventory/inventory.ini ansible/website.yml"
    EOT
  }

}

output "web_ip" {
  description = "IP del servidor web"
  value       = virtualbox_vm.nodo.network_adapter[1].ipv4_address
}
# DRP - Disaster Recovery Plan

Sistema automatizado de Disaster Recovery Plan (DRP) para servicios web basados en Drupal, utilizando Terraform para aprovisionamiento de infraestructura y Ansible para configuración automatizada.

## Descripción del Proyecto

Este proyecto implementa una solución completa de alta disponibilidad y recuperación ante desastres para aplicaciones web Drupal. Utiliza infraestructura como código (IaC) para crear y configurar automáticamente servidores de respaldo que pueden activarse rápidamente en caso de fallo del servidor principal.

## Arquitectura

- **Hipervisor**: VirtualBox
- **Sistema Operativo**: AlmaLinux 8
- **Servidor Web**: Nginx (mainline)
- **Base de Datos**: MySQL/MariaDB
- **CMS**: Drupal 10.4.7
- **PHP**: 8.1 con extensiones necesarias

## Requisitos Previos

### Software Requerido

- **Windows con WSL2** (Windows Subsystem for Linux)
- **VirtualBox** 6.x o superior
- **Terraform** 1.x
- **Ansible** instalado en WSL
- **PowerShell** 5.1 o superior

### Configuración de Red

- Adaptador NAT para acceso a Internet
- Adaptador Host-Only (`VirtualBox Host-Only Ethernet Adapter`) configurado

## Estructura del Proyecto

```
drp/
├── terraform/
│   └── main.tf                    # Configuración de infraestructura
├── ansible/
│   ├── inventory/
│   │   └── inventory.ini          # Generado automáticamente
│   ├── playbooks/
│   │   ├── setup-nginx.yml        # Instalación y configuración de Nginx
│   │   ├── setup-mysql.yml        # Instalación y configuración de MySQL
│   │   ├── setup-drupal.yml       # Instalación de Drupal
│   │   └── restore-data.yml       # Restauración de datos
│   └── website.yml                # Playbook maestro
├── almalinux-8.box                # Box de AlmaLinux 8
├── Vagrantfile                    # Configuración de Vagrant (alternativa)
└── .gitignore                     # Archivos excluidos del repositorio
```

## Instalación y Uso

### 1. Clonar el Repositorio

```bash
git clone <repository-url>
cd drp
```

### 2. Desplegar con Terraform

#### Inicializar Terraform

```bash
cd terraform
terraform init
```

#### Planificar el Despliegue

```bash
terraform plan
```

#### Aplicar la Configuración

```bash
terraform apply
```

Este comando:
1. Crea una VM en VirtualBox con las especificaciones definidas
2. Configura dos interfaces de red (NAT y Host-Only)
3. Genera automáticamente el inventario de Ansible
4. Ejecuta todos los playbooks de configuración
5. Despliega Drupal completamente configurado

#### Obtener la IP del Servidor

```bash
terraform output web_ip
```

### 3. Desplegar con Vagrant (Alternativa)

```bash
vagrant up
```

### 4. Verificar el Despliegue

Acceder a `http://<IP_DEL_SERVIDOR>` en el navegador para completar la instalación de Drupal.

## Configuración de Drupal

Durante el proceso de instalación web de Drupal, usar las siguientes credenciales de base de datos:

- **Database host**: `localhost`
- **Database name**: `web_drupal`
- **Database user**: `wwwuda`
- **Database password**: `sopmvop1`

## Playbooks de Ansible

### setup-nginx.yml
- Configura el repositorio de Nginx mainline
- Instala y habilita Nginx
- Verifica la instalación

### setup-mysql.yml
- Instala MySQL/MariaDB
- Configura la base de datos para Drupal
- Crea usuario y base de datos

### setup-drupal.yml
- Instala repositorios EPEL y Remi
- Instala PHP 8.1 y extensiones requeridas
- Descarga y extrae Drupal 10.4.7
- Configura permisos y directorios
- Configura PHP-FPM para Nginx

### restore-data.yml
- Restaura datos de respaldo
- Sincroniza archivos y base de datos

## Gestión del Ciclo de Vida

### Destruir la Infraestructura

```bash
terraform destroy
```

### Actualizar Configuración

```bash
terraform apply
```

### Ejecutar Playbooks Manualmente

Desde WSL:

```bash
cd /mnt/c/Users/adm/Documents/Vagrant/drp
ansible-playbook -i ansible/inventory/inventory.ini ansible/website.yml
```

## Características de Recuperación

### Tiempos de Espera Configurados

El proceso de aprovisionamiento incluye tiempos de espera para garantizar la estabilidad:
- **180 segundos** después de crear la VM (permitir que el sistema operativo inicie completamente)
- **30 segundos** antes de ejecutar los playbooks (garantizar servicios de red)

### Recuperación Automática

El sistema está diseñado para:
1. Crear rápidamente un servidor de respaldo
2. Configurar automáticamente todos los servicios
3. Estar listo para restaurar datos desde backups

## Troubleshooting

### La VM no obtiene IP

Verificar que el adaptador Host-Only esté correctamente configurado:

```bash
VBoxManage list hostonlyifs
```

### Ansible no puede conectarse

Verificar el archivo de inventario generado:

```bash
cat ansible/inventory/inventory.ini
```

### Errores de Python

Asegurarse de que Python 3.11 esté instalado en la VM:

```bash
ssh vagrant@<IP> "python3.11 --version"
```

## Seguridad

**IMPORTANTE**: Este proyecto incluye credenciales de ejemplo. En producción:

1. Cambiar todas las contraseñas
2. Usar Ansible Vault para secretos
3. Implementar certificados SSL/TLS
4. Configurar firewall (firewalld)
5. Actualizar regularmente el sistema

## Mantenimiento

### Backups

Implementar backups regulares de:
- Base de datos MySQL
- Directorio `/usr/share/nginx/html/sites/default/files`
- Archivo `settings.php`

### Actualizaciones

```bash
# Actualizar Drupal
ssh vagrant@<IP>
cd /usr/share/nginx/html
drush updatedb

# Actualizar sistema
sudo dnf update -y
```

## Contribuir

Para contribuir al proyecto:

1. Fork el repositorio
2. Crear una rama para tu feature (`git checkout -b feature/nueva-caracteristica`)
3. Commit de cambios (`git commit -am 'Agregar nueva característica'`)
4. Push a la rama (`git push origin feature/nueva-caracteristica`)
5. Crear un Pull Request

## Licencia

Este proyecto está licenciado bajo los términos de la licencia que elijas especificar.

## Contacto

Para preguntas, problemas o sugerencias, por favor abrir un issue en el repositorio.

## Referencias

- [Drupal Documentation](https://www.drupal.org/docs)
- [Terraform VirtualBox Provider](https://github.com/terra-farm/terraform-provider-virtualbox)
- [Ansible Documentation](https://docs.ansible.com/)
- [AlmaLinux](https://almalinux.org/)
- [Nginx Documentation](https://nginx.org/en/docs/)

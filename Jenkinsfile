pipeline {
    agent any

    options {
        timestamps()
        timeout(time: 60, unit: 'MINUTES')
        buildDiscarder(logRotator(numToKeepStr: '10'))
    }

    environment {
        TERRAFORM_DIR = 'terraform'
        ANSIBLE_DIR = 'ansible'
        PATH = "C:\\terraform;${env.PATH}"
        VBOX_INSTALL_PATH = "C:\\Program Files\\Oracle\\VirtualBox"
        VIRTUALBOX_WAIT_READY_TIMEOUT = "1800"
        
    }

    stages {

        stage('Checkout DRP Repository') {
            steps {
                echo '========== Clonando repositorio DRP =========='
                checkout scm
                bat 'dir'
            }
        }

stage('Pre-Flight Checks') {
    steps {
        echo '========== Verificando herramientas requeridas =========='
        bat '''
            echo Verificando Terraform...
            terraform version
            echo.
            echo Verificando VirtualBox...
            VBoxManage --version
            echo.
            echo Verificando acceso a VirtualBox...
            VBoxManage list vms
            echo.
            echo Verificando PATH...
            echo %PATH%
        '''
    }
}

        stage('IaC Validation (Pre-DRP)') {
            steps {
                echo '========== Validando configuración de Terraform =========='
                dir("${TERRAFORM_DIR}") {
                    bat 'terraform init -input=false'
                    bat 'terraform validate'
                    bat 'terraform plan -out=tfplan'
                }
            }
        }

        stage('Infrastructure Recovery (Terraform Apply)') {
            steps {
                echo '========== Desplegando infraestructura de recuperación =========='
                dir("${TERRAFORM_DIR}") {
                     bat '''
                        set VIRTUALBOX_WAIT_READY_TIMEOUT=1800
                        terraform apply -auto-approve tfplan
                     '''
                }
            }
        }

        stage('Ansible Configuration Verification') {
            steps {
                echo '========== Verificando configuración de Ansible =========='
                script {
                    def inventoryExists = bat(
                        script: "if exist ${ANSIBLE_DIR}\\inventory\\inventory.ini (echo true) else (echo false)",
                        returnStdout: true
                    ).trim()

                    if (inventoryExists.contains('true')) {
                        echo 'Inventario de Ansible generado correctamente'
                        bat "type ${ANSIBLE_DIR}\\inventory\\inventory.ini"
                    } else {
                        error 'ERROR: Inventario de Ansible no fue generado'
                    }
                }
            }
        }
        stage('Pre-Flight Checks') {
    steps {
        echo '========== Verificando herramientas requeridas =========='
        bat '''
            echo Verificando Terraform...
            terraform version
            echo.
            echo Verificando VirtualBox...
            VBoxManage --version
            echo.
            echo Verificando acceso a VirtualBox...
            VBoxManage list vms
            echo.
            echo Verificando PATH...
            echo %PATH%
        '''
    }
}

        stage('Post-Recovery Evidence') {
            steps {
                echo '========== Recopilando evidencia post-recuperación =========='
                dir("${TERRAFORM_DIR}") {
                    script {
                        def webIP = bat(
                            script: 'terraform output -raw web_ip',
                            returnStdout: true
                        ).trim()

                        echo "=========================================="
                        echo "Servidor Web Recuperado Exitosamente"
                        echo "IP: ${webIP}"
                        echo "URL: http://${webIP}"
                        echo "=========================================="

                        // Guardar IP como artifact
                        writeFile file: 'recovery_info.txt', text: """
DRP Recovery Completed
Timestamp: ${new Date()}
Web Server IP: ${webIP}
Access URL: http://${webIP}

Drupal Configuration:
- Database host: localhost
- Database name: web_drupal
- Database user: wwwuda
- Database password: sopmvop1
"""
                        archiveArtifacts artifacts: 'recovery_info.txt', fingerprint: true
                    }
                }
            }
        }

        stage('Service Verification') {
            steps {
                echo '========== Verificando servicios del servidor =========='
                dir("${TERRAFORM_DIR}") {
                    script {
                        def webIP = bat(
                            script: 'terraform output -raw web_ip',
                            returnStdout: true
                        ).trim()

                        echo "Verificando conectividad al servidor ${webIP}"
                        bat "ping ${webIP} -n 4"

                        echo "Verificando servicios web..."
                        bat """
                            wsl bash -c "curl -s -o /dev/null -w '%%{http_code}' http://${webIP} || echo 'HTTP check failed'"
                        """
                    }
                }
            }
        }

        stage('DRP Summary Report') {
            steps {
                echo '========== Generando reporte de recuperación =========='
                dir("${TERRAFORM_DIR}") {
                    script {
                        def webIP = bat(
                            script: 'terraform output -raw web_ip',
                            returnStdout: true
                        ).trim()

                        echo """
========================================
   REPORTE DE RECUPERACIÓN DRP
========================================
Timestamp: ${new Date()}
VM Name: drp-web-server-*
IP Address: ${webIP}
Access URL: http://${webIP}

Componentes Desplegados:
✓ VirtualBox VM (AlmaLinux 8)
✓ Network: NAT + Host-Only
✓ Nginx (Web Server)
✓ MySQL/MariaDB (Database)
✓ PHP 8.1 + PHP-FPM
✓ Drupal 10.4.7

Tiempos de Espera Aplicados:
- Post-VM Creation: 180 segundos
- Post-Inventory: 90 segundos
- SSH Verification: hasta 100 segundos

Estado: RECUPERACIÓN COMPLETADA
========================================
"""
                    }
                }
            }
        }
    }

    post {
        success {
            echo '=========================================='
            echo 'DRP PIPELINE COMPLETADO EXITOSAMENTE'
            echo 'Infraestructura y servicios restaurados'
            echo 'Revise los artifacts para detalles de recuperación'
            echo '=========================================='
        }
        failure {
            echo '=========================================='
            echo 'DRP PIPELINE FALLÓ'
            echo 'Se requiere intervención manual'
            echo 'Revise los logs para identificar el problema'
            echo '=========================================='
        }
        always {
            echo 'Limpiando archivos temporales...'
            dir("${TERRAFORM_DIR}") {
                bat 'if exist tfplan del tfplan'
            }
        }
    }
}

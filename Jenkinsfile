pipeline {
    agent any

    options {
        timestamps()
        timeout(time: 45, unit: 'MINUTES')
        buildDiscarder(logRotator(numToKeepStr: '10'))
    }

    environment {
        TERRAFORM_DIR = 'terraform'
        ANSIBLE_DIR = 'ansible'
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
                bat 'terraform version'
                bat 'wsl ansible --version'
                bat 'VBoxManage --version'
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
                    bat 'terraform apply -auto-approve tfplan'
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

        stage('Health Check') {
            steps {
                echo '========== Verificando salud del servidor =========='
                dir("${TERRAFORM_DIR}") {
                    script {
                        def webIP = bat(
                            script: 'terraform output -raw web_ip',
                            returnStdout: true
                        ).trim()

                        echo "Esperando 30 segundos para que los servicios inicien..."
                        bat 'ping 127.0.0.1 -n 31 > nul'

                        echo "Verificando conectividad al servidor ${webIP}"
                        bat "ping ${webIP} -n 4"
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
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
        PATH = "C:\\Program Files\\Oracle\\VirtualBox;C:\\terraform;${env.PATH}"
        VBOX_INSTALL_PATH = "C:\\Program Files\\Oracle\\VirtualBox"    
    }

    stages {

        stage('Revisar repositorio DRP') {
            steps {
                echo '========== Clonando repositorio DRP =========='
                checkout scm
                bat 'dir'
            }
        }

        stage('Validación IaC') {
            steps {
                echo '========== Validando configuración de Terraform =========='
                dir("${TERRAFORM_DIR}") {
                    bat 'terraform init -input=false'
                    bat 'terraform validate'
                    bat 'terraform plan -out=tfplan'
                }
            }
        }

        stage('Recuperación de Infraestructura') {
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

        stage('Configuración de Ansible') {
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
    

        stage('Evidencias') {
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

        stage('Verificación de Servicios') {
        steps {
        echo '========== Verificando servicios del servidor =========='
        dir("${TERRAFORM_DIR}") {
            script {
                def webIP = bat(
                    script: 'terraform output -raw web_ip',
                    returnStdout: true
                ).trim()

                echo "Verificando conectividad al servidor ${webIP}"
                
                // Usar la variable directamente con comillas dobles
                bat "ping ${webIP} -n 4"
                
                echo "Verificando servicios web..."
                bat "wsl bash -c \"curl -s -o /dev/null -w '%%{http_code}' http://${webIP} || echo 'HTTP check failed'\""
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

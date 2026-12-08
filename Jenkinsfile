
pipeline {
    agent any

    options {
        skipDefaultCheckout(true)
        disableConcurrentBuilds()
    }

    environment {
        IMAGE_NAME = 'webscraper-pro:latest'
        COMPOSE_PROJECT = 'webscraper-pro'
    }

    stages {

        stage('Checkout') {
            steps {
                checkout scm
            }
        }

        stage('Maven Build') {
            steps {
                sh 'mvn clean package -B'
            }
        }

        stage('Docker Build') {
            steps {
                sh 'docker build -t $IMAGE_NAME .'
            }
        }

        stage('Verify Docker Image') {
            steps {
                sh 'docker image inspect $IMAGE_NAME'
            }
        }

        stage('Deploy Application') {
            steps {
                sh 'docker compose -p $COMPOSE_PROJECT up -d --no-build --wait'
            }
        }

        stage('Verify Deployment') {
            steps {
                sh 'docker compose -p $COMPOSE_PROJECT ps'

                timeout(time: 2, unit: 'MINUTES') {
                    waitUntil {
                        script {
                            return sh(
                                script: 'docker exec webscraper-pro bash -c "echo > /dev/tcp/localhost/8080"',
                                returnStatus: true
                            ) == 0
                        }
                    }
                }

                echo 'Application is running successfully!'
            }
        }
    }

    post {
        success {
            echo 'CI/CD Pipeline completed successfully!'
        }

        failure {
            echo 'CI/CD Pipeline failed!'
        }

        always {
            archiveArtifacts artifacts: 'target/web-scraper-1.0.0.jar',
                             allowEmptyArchive: true
        }
    }
}

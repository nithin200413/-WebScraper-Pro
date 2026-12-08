def runCommand(String command) {
    if (isUnix()) {
        sh command
    } else {
        bat command
    }
}

def runDockerCommand(String command) {
    if (!isUnix() && bat(script: '@where docker.exe >nul 2>&1', returnStatus: true) != 0) {
        def dockerHome = tool(name: 'WebScraper Docker', type: 'org.jenkinsci.plugins.docker.commons.tools.DockerTool')
        withEnv(["PATH+WEBSCRAPER_DOCKER=${dockerHome}/bin"]) {
            bat command
        }
    } else {
        runCommand(command)
    }
}

pipeline {
    agent any

    options {
        skipDefaultCheckout()
        disableConcurrentBuilds()
    }

    stages {
        stage('Checkout Source Code') {
            steps {
                checkout scm
            }
        }
        stage('Install Dependencies') {
            steps {
                script {
                    runCommand('mvn -B dependency:go-offline')
                }
            }
        }
        stage('Run Tests') {
            steps {
                script {
                    runCommand('mvn -B clean test')
                }
            }
        }
        stage('Build Application') {
            steps {
                script {
                    runCommand('mvn -B -DskipTests package')
                }
                archiveArtifacts artifacts: 'target/web-scraper-1.0.0.jar'
            }
        }
        stage('Build Docker Image') {
            steps {
                script {
                    runDockerCommand('docker build -t webscraper-pro:latest .')
                }
            }
        }
        stage('Verify Docker Image') {
            steps {
                script {
                    runDockerCommand('docker image inspect --format "{{.Id}}" webscraper-pro:latest')
                }
            }
        }
    }
}

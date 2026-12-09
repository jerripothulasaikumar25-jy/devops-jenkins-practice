pipeline {
    agent any

    stages {
        stage('git checkout') {
            steps {
                echo 'Cloning the git project repo'
                git branch: 'main', 
                    url: 'https://github.com/devopstraininghub/mindcircuit18d.git'
            }
        }
                
        stage('Build Artifact') {
            steps {
                echo 'Building the artifact using maven'
                sh 'mvn clean install'
            }
        }

        stage('deploy') {
            steps {
                echo 'Deploying to tomcat'
                deploy adapters: [tomcat9(alternativeDeploymentContext: '', 
                    credentialsId: 'tomcat', 
                    path: '', 
                    url: 'http://52.23.237.126:8090/')], 
                    contextPath: 'b18app', 
                    onFailure: false, 
                    war: '**/*.war'
            }
        }        
    }
}

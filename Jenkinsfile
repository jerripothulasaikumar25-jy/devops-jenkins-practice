pipeline {
    agent any

    options {
        timestamps()
        timeout(time: 20, unit: 'MINUTES')
        disableConcurrentBuilds()
        buildDiscarder(logRotator(numToKeepStr: '10'))
    }

    environment {
        // Change REPO_URL to YOUR GitHub repository before running
        REPO_URL     = 'https://github.com/devopstraininghub/mindcircuit18d.git'
        BRANCH       = 'main'
        TOMCAT_URL   = 'http://52.23.237.126:8090/'
        CONTEXT_PATH = 'b18app'
    }

    stages {
        stage('git checkout') {
            steps {
                echo 'Cloning the git project repo'
                script {
                    def scmVars = git branch: env.BRANCH, url: env.REPO_URL
                    env.GIT_SHORT = scmVars.GIT_COMMIT.take(7)
                }
            }
        }

        stage('Build Artifact') {
            steps {
                echo 'Building the artifact using maven'
                // build.number and git.commit end up in the WAR manifest
                // and are displayed live on the website
                sh "mvn -B clean install -Dbuild.number=${env.BUILD_NUMBER} -Dgit.commit=${env.GIT_SHORT}"
            }
        }

        stage('Archive Artifact') {
            steps {
                archiveArtifacts artifacts: 'target/*.war', fingerprint: true
            }
        }

        // ---- Practice stage 1: uncomment after SonarQube is set up ----
        // stage('SonarQube Scan') {
        //     steps {
        //         withSonarQubeEnv('sonar') {
        //             sh 'mvn -B sonar:sonar'
        //         }
        //     }
        // }

        // ---- Practice stage 2: uncomment after Nexus credentials are in settings.xml ----
        // stage('Publish to Nexus') {
        //     steps {
        //         sh 'mvn -B deploy -DskipTests'
        //     }
        // }

        stage('deploy') {
            steps {
                echo 'Deploying to tomcat'
                deploy adapters: [tomcat9(alternativeDeploymentContext: '',
                                          credentialsId: 'tomcat',
                                          path: '',
                                          url: env.TOMCAT_URL)],
                       contextPath: env.CONTEXT_PATH,
                       onFailure: false,
                       war: '**/*.war'
            }
        }
    }

    post {
        success {
            echo "SUCCESS: ${env.TOMCAT_URL}${env.CONTEXT_PATH}/ now runs build #${env.BUILD_NUMBER} (${env.GIT_SHORT})"
        }
        failure {
            echo "FAILED: check the stage that turned red in the Jenkins console output"
        }
        always {
            cleanWs()
        }
    }
}

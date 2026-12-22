pipeline {
    agent any

    environment {
        APP_NAME  = 'shopcalc-215'
        HOST_PORT = '8215'
        REG_NO    = 'FA23-BSE-215'
    }

    triggers {
        pollSCM('* * * * *')
    }

    stages {
        stage('Build') {
            steps {
                sh 'mvn -B clean compile'
            }
        }

        stage('Test') {
            steps {
                sh 'mvn -B test'
            }
            post {
                always {
                    junit 'target/surefire-reports/*.xml'
                }
            }
        }

        stage('Package') {
            steps {
                sh 'mvn -B package -DskipTests'
                archiveArtifacts artifacts: 'target/shopcalc.jar', fingerprint: true
            }
        }

        stage('Docker Image Build') {
            steps {
                sh "docker build -t ${APP_NAME}:${BUILD_NUMBER} -t ${APP_NAME}:latest ."
            }
        }

        stage('Manual Approval') {
            steps {
                timeout(time: 10, unit: 'MINUTES') {
                    input message: "Approve deployment of ${APP_NAME}:${BUILD_NUMBER} to port ${HOST_PORT}?",
                          ok: 'Deploy'
                }
            }
        }

        stage('Deploy') {
            steps {
                sh """
                    docker rm -f ${APP_NAME} || true
                    docker run -d --name ${APP_NAME} --restart always \
                      -p ${HOST_PORT}:8080 -e REG_NO=${REG_NO} \
                      ${APP_NAME}:${BUILD_NUMBER}
                    sleep 4
                """
            }
        }

        stage('Smoke Test') {
            steps {
                sh """
                    RES1=\$(curl -sf http://localhost:${HOST_PORT}/score?x=5 | tr -d '\\r\\n')
                    echo "score(5) = \$RES1 (expected 57)"
                    test "\$RES1" = "57"

                    RES2=\$(curl -sf http://localhost:${HOST_PORT}/score?x=10 | tr -d '\\r\\n')
                    echo "score(10) = \$RES2 (expected 107)"
                    test "\$RES2" = "107"
                """
            }
        }
    }

    post {
        success {
            echo "SUCCESS: ${APP_NAME} build #${BUILD_NUMBER} deployed and smoke-tested on port ${HOST_PORT}."
        }
        failure {
            echo "FAILURE: ${APP_NAME} build #${BUILD_NUMBER} failed. Check stage logs."
        }
        always {
            sh 'docker image prune -f || true'
        }
    }
}

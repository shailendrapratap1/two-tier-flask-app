@Library("Shared") _

pipeline {
    agent { label "dev" }

    stages {
        stage("Code Clone") {
            steps {
                git url: "https://github.com/LondheShubham153/two-tier-flask-app.git", branch: "master"
            }
        }

        stage("Trivy File System Scan") {
            steps {
                sh "trivy fs --exit-code 0 --severity HIGH,CRITICAL ."
            }
        }

        stage("Build") {
            steps {
                sh "docker build -t two-tier-flask-app ."
            }
        }

        stage("Test") {
            steps {
                sh """
                    python3 -m venv .venv
                    .venv/bin/pip install -q -r requirements-dev.txt
                    .venv/bin/pytest
                """
            }
        }

        stage("Push to Docker Hub") {
            steps {
                withCredentials([usernamePassword(
                    credentialsId: "dockerHubCreds",
                    usernameVariable: "DOCKER_USER",
                    passwordVariable: "DOCKER_PASS"
                )]) {
                    sh """
                        echo "\$DOCKER_PASS" | docker login -u "\$DOCKER_USER" --password-stdin
                        docker tag two-tier-flask-app:latest "\$DOCKER_USER/two-tier-flask-app:latest"
                        docker push "\$DOCKER_USER/two-tier-flask-app:latest"
                    """
                }
            }
        }

        stage("Deploy") {
            steps {
                sh "docker compose up -d --build flask-app"
            }
        }
    }

    post {
        success {
            script {
                try {
                    emailext(
                        from: "mentor@trainwithshubham.com",
                        to: "mentor@trainwithshubham.com",
                        body: "Build success for Demo CICD App",
                        subject: "Build success for Demo CICD App"
                    )
                } catch (err) {
                    echo "Email notification skipped: ${err}"
                }
            }
        }
        failure {
            script {
                try {
                    emailext(
                        from: "mentor@trainwithshubham.com",
                        to: "mentor@trainwithshubham.com",
                        body: "Build Failed for Demo CICD App",
                        subject: "Build Failed for Demo CICD App"
                    )
                } catch (err) {
                    echo "Email notification skipped: ${err}"
                }
            }
        }
    }
}

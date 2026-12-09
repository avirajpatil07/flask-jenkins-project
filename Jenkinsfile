pipeline {
    agent any

    environment {
        IMAGE_NAME = 'flask-student-app'
    }

    stages {

        stage('Checkout') {
            steps {
                echo 'Source code is checked out from GitHub'
            }
        }

        stage('Validate Files') {
            steps {
                sh '''
                    set -e
                    test -f app.py
                    test -f requirements.txt
                    test -f Dockerfile
                    test -f test.sh
                    echo "All project files are available"
                '''
            }
        }

        stage('Automated Test') {
            steps {
                sh '''
                    chmod +x test.sh
                    ./test.sh
                '''
            }
        }

        stage('Build Docker Image') {
            steps {
                sh '''
                    docker build \
                      -t ${IMAGE_NAME}:${BUILD_NUMBER} \
                      .
                '''
            }
        }

        stage('Run Flask Container') {
            steps {
                sh '''
                    CONTAINER_NAME="flask-ci-${BUILD_NUMBER}"

                    docker rm -f "$CONTAINER_NAME" || true

                    docker run -d \
                      --name "$CONTAINER_NAME" \
                      -p 5000:5000 \
                      ${IMAGE_NAME}:${BUILD_NUMBER}
                '''
            }
        }

        stage('Test Flask Application') {
            steps {
                sh '''
                    set -e

                    for i in $(seq 1 15); do
                        if curl -fsS http://localhost:5000/health; then
                            echo "Flask application is responding"
                            exit 0
                        fi

                        echo "Waiting for Flask application..."
                        sleep 2
                    done

                    echo "Flask application did not respond"
                    exit 1
                '''
            }
        }
    }

    post {
        success {
            echo 'CI/CD pipeline completed successfully!'
            echo 'Flask application is running on port 5000'
        }

        failure {
            echo 'Pipeline failed. Check the console output.'
        }

        always {
            echo 'Pipeline execution completed.'
        }
    }
}

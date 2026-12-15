pipeline {
    agent {
        label 'rootless-docker'
    }

    stages {
        stage('Checkout') {
            steps {
                git branch: 'frontend-development',
                    url: 'https://github.com/GithmiJayakody/ApartmentCare.git'
            }
        }

        stage('Build Backend Image') {
            steps {
                sh 'docker build -t githmikj/apartmentcare-backend:latest ./Backend'
            }
        }

        stage('Build Frontend Image') {
            steps {
                sh '''
                    docker build \
                        --build-arg VITE_API_URL=https://aca-apartmentcare-backend.bravecliff-13ac6c55.eastasia.azurecontainerapps.io/api \
                        -t pamudithilhara/apartmentcare-frontend:latest \
                        ./Frontend
                '''
            }
        }

        stage('Push Images to Docker Hub') {
            steps {
                // Push Backend Image
                withCredentials([
                    usernamePassword(
                        credentialsId: 'docker-hub-backend',
                        usernameVariable: 'DOCKERHUB_USER',
                        passwordVariable: 'DOCKERHUB_TOKEN'
                    )
                ]) {
                    sh '''
                        set +x
                        echo "$DOCKERHUB_TOKEN" | docker login \
                            --username "$DOCKERHUB_USER" \
                            --password-stdin
        
                        docker push githmikj/apartmentcare-backend:latest
                        docker logout
                    '''
                }
        
                // Push Frontend Image
                withCredentials([
                    usernamePassword(
                        credentialsId: 'docker-hub-creds',
                        usernameVariable: 'DOCKERHUB_USER',
                        passwordVariable: 'DOCKERHUB_TOKEN'
                    )
                ]) {
                    sh '''
                        set +x
                        echo "$DOCKERHUB_TOKEN" | docker login \
                            --username "$DOCKERHUB_USER" \
                            --password-stdin
        
                        docker push pamudithilhara/apartmentcare-frontend:latest
                        docker logout
                    '''
                }
            }
        }
    }

    post {
        always {
            sh 'docker logout || true'
        }
        success {
            echo 'ApartmentCare Pipeline completed successfully!'
            echo 'Docker images pushed to Docker Hub!'
        }
        failure {
            echo 'ApartmentCare Pipeline failed. Check the console output.'
        }
    }
}

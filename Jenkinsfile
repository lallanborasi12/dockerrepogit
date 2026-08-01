pipeline {
    agent any

    environment {
        IMAGE_NAME = "lallanborasi/myportfolio"
        CONTAINER_NAME = "myportfolio"
    }

    stages {

        stage('Checkout') {
            steps {
                git branch: 'main',
                url: 'git@github.com:lallanborasi12/dockerrepogit.git'
            }
        }

        stage('Build Image') {
            steps {
                sh 'docker build -t $IMAGE_NAME:$BUILD_NUMBER .'
            }
        }

        stage('Docker Login & Push') {
            steps {
                script {
                    docker.withRegistry('', 'dockerhub') {
                        sh '''
                        docker tag $IMAGE_NAME:$BUILD_NUMBER $IMAGE_NAME:latest
                        docker push $IMAGE_NAME:$BUILD_NUMBER
                        docker push $IMAGE_NAME:latest
                        '''
                    }
                }
            }
        }

        stage('Deploy') {
            steps {
                sh '''
                docker stop $CONTAINER_NAME || true
                docker rm $CONTAINER_NAME || true

                docker pull $IMAGE_NAME:latest

                docker run -d \
                  --name $CONTAINER_NAME \
                  --restart unless-stopped \
                  -p 3000:3000 \
                  $IMAGE_NAME:latest
                '''
            }
        }

        stage('Verify') {
            steps {
                sh '''
                docker ps
                docker images
                docker logs $CONTAINER_NAME --tail 20 || true
                '''
            }
        }
    }

    post {
        success {
            echo 'Deployment Successful'
        }

        failure {
            echo 'Deployment Failed'
        }
    }
}

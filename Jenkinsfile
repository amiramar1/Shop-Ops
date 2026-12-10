
pipeline {
    agent any

    environment {
        AWS_REGION = 'us-east-1'
        ECR_PREFIX = 'shopops'
        SERVICES = 'ui catalog cart orders checkout'
    }

    stages {
        stage('Checkout') {
            steps {
                checkout scm
            }
        }

        stage('Install Dependencies') {
            steps {
                sh 'yarn install --immutable'
            }
        }
        stage('Get AWS Account') {
            steps {
                script {
                    env.AWS_ACCOUNT_ID = sh(
                        script: 'aws sts get-caller-identity --query Account --output text',
                        returnStdout: true
                    ).trim()

                    env.ECR_REGISTRY =
                        "${env.AWS_ACCOUNT_ID}.dkr.ecr.${env.AWS_REGION}.amazonaws.com"
                }
            }
        }

        stage('Build Docker Images') {
            steps {
                sh '''
                    set -e

                    for service in $SERVICES; do
                        echo "Building $service..."

                        docker build \
                          -t "$ECR_REGISTRY/$ECR_PREFIX/$service:$BUILD_NUMBER" \
                          "./src/$service"
                    done

                    yarn nx run-many -t container \
                      --projects=tag:service \
                      --tags "${ECR_REGISTRY}/${ECR_PREFIX}/{projectName}:${BUILD_NUMBER}"
                '''
            }
        }

        stage('Trivy Security Scan') {
            steps {
                sh '''
                    set -e

                    for service in $SERVICES; do
                        trivy image \
                          --severity HIGH,CRITICAL \
                          --exit-code 1 \
                          "$ECR_REGISTRY/$ECR_PREFIX/$service:$BUILD_NUMBER"
                    for service in ui catalog cart orders checkout; do
                        trivy image \
                          --severity HIGH,CRITICAL \
                          --exit-code 1 \
                          "${ECR_REGISTRY}/${ECR_PREFIX}/${service}:${BUILD_NUMBER}"
                    done
                '''
            }
        }

        stage('Login and Push to ECR') {
            steps {
                sh '''
                    set -e

                    aws ecr get-login-password --region "$AWS_REGION" |
                      docker login --username AWS --password-stdin "$ECR_REGISTRY"

                    for service in $SERVICES; do
                        docker push \
                          "$ECR_REGISTRY/$ECR_PREFIX/$service:$BUILD_NUMBER"
                    aws ecr get-login-password --region "$AWS_REGION" |
                      docker login --username AWS --password-stdin "$ECR_REGISTRY"

                    for service in ui catalog cart orders checkout; do
                        docker push \
                          "${ECR_REGISTRY}/${ECR_PREFIX}/${service}:${BUILD_NUMBER}"
                    done
                '''
            }
        }
    }

    post {
        always {
            deleteDir()
        }
    }
}

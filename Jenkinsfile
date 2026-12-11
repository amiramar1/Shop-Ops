
pipeline {
    agent any

    environment {
        AWS_REGION = 'us-east-1'
        ECR_PREFIX = 'shopops'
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
                    yarn nx run-many -t container \
                      --projects=tag:service \
                      --tags "${ECR_REGISTRY}/${ECR_PREFIX}/{projectName}:${BUILD_NUMBER}"
                '''
            }
        }

        stage('Trivy Security Scan') {
            steps {
                sh '''
                    export TMPDIR=/var/lib/jenkins/tmp
                    mkdir -p "$TMPDIR"

                    for service in ui catalog cart orders checkout; do
                        trivy image \
                          --severity HIGH,CRITICAL \
                          --exit-code 0 \
                          "${ECR_REGISTRY}/${ECR_PREFIX}/${service}:${BUILD_NUMBER}"
                    done
                '''
            }
        }

        stage('Login and Push to ECR') {
            steps {
                sh '''
                    aws ecr get-login-password --region "$AWS_REGION" |
                      docker login --username AWS --password-stdin "$ECR_REGISTRY"

                    for service in ui catalog cart orders checkout; do
                        docker push \
                          "${ECR_REGISTRY}/${ECR_PREFIX}/${service}:${BUILD_NUMBER}"
                    done
                '''
            }
        }

        stage('Deploy to EKS') {
            steps {
                sh '''
                    set -e

                    helm upgrade ui src/ui/chart \
                      -n retail \
                      --reuse-values \
                      --set image.repository="${ECR_REGISTRY}/${ECR_PREFIX}/ui" \
                      --set-string image.tag="${BUILD_NUMBER}" \
                      --wait \
                      --timeout 5m

                    helm upgrade catalog src/catalog/chart \
                      -n retail \
                      --reuse-values \
                      --set image.repository="${ECR_REGISTRY}/${ECR_PREFIX}/catalog" \
                      --set-string image.tag="${BUILD_NUMBER}" \
                      --wait \
                      --timeout 5m

                    helm upgrade carts src/cart/chart \
                      -n retail \
                      --reuse-values \
                      --set image.repository="${ECR_REGISTRY}/${ECR_PREFIX}/cart" \
                      --set-string image.tag="${BUILD_NUMBER}" \
                      --wait \
                      --timeout 5m

                    helm upgrade orders src/orders/chart \
                      -n retail \
                      --reuse-values \
                      --set image.repository="${ECR_REGISTRY}/${ECR_PREFIX}/orders" \
                      --set-string image.tag="${BUILD_NUMBER}" \
                      --wait \
                      --timeout 5m

                    helm upgrade checkout src/checkout/chart \
                      -n retail \
                      --reuse-values \
                      --set image.repository="${ECR_REGISTRY}/${ECR_PREFIX}/checkout" \
                      --set-string image.tag="${BUILD_NUMBER}" \
                      --wait \
                      --timeout 5m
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

pipeline {
    agent any

    environment {
        AWS_REGION      = 'ap-south-1'
        ECR_REGISTRY    = "${AWS_ACCOUNT_ID}.dkr.ecr.${AWS_REGION}.amazonaws.com"
        IMAGE_NAME      = 'charan-eks-app'
        IMAGE_TAG       = "${BUILD_NUMBER}"
        CLUSTER_NAME    = 'charan-eks-cluster'
        HELM_RELEASE    = 'myapp'
        NAMESPACE       = 'production'
    }

    stages {
        stage('Checkout') {
            steps {
                checkout scm
                echo "Branch: ${env.BRANCH_NAME} | Build: ${BUILD_NUMBER}"
            }
        }

        stage('SonarQube Analysis') {
            steps {
                withSonarQubeEnv('SonarQube') {
                    sh 'mvn sonar:sonar -Dsonar.projectKey=eks-microservice'
                }
            }
        }

        stage('Quality Gate') {
            steps {
                timeout(time: 5, unit: 'MINUTES') {
                    waitForQualityGate abortPipeline: true
                }
            }
        }

        stage('Build & Push Docker Image') {
            steps {
                script {
                    sh """
                        aws ecr get-login-password --region ${AWS_REGION} | \
                        docker login --username AWS --password-stdin ${ECR_REGISTRY}

                        docker build -t ${IMAGE_NAME}:${IMAGE_TAG} .
                        docker tag ${IMAGE_NAME}:${IMAGE_TAG} ${ECR_REGISTRY}/${IMAGE_NAME}:${IMAGE_TAG}
                        docker tag ${IMAGE_NAME}:${IMAGE_TAG} ${ECR_REGISTRY}/${IMAGE_NAME}:latest

                        docker push ${ECR_REGISTRY}/${IMAGE_NAME}:${IMAGE_TAG}
                        docker push ${ECR_REGISTRY}/${IMAGE_NAME}:latest
                    """
                }
            }
        }

        stage('Update Kubeconfig') {
            steps {
                sh "aws eks update-kubeconfig --region ${AWS_REGION} --name ${CLUSTER_NAME}"
            }
        }

        stage('Helm Deploy') {
            steps {
                sh """
                    helm upgrade --install ${HELM_RELEASE} ./helm \
                        -f helm/values-prod.yaml \
                        --set image.tag=${IMAGE_TAG} \
                        --namespace ${NAMESPACE} \
                        --create-namespace \
                        --wait \
                        --timeout 5m
                """
            }
        }

        stage('Verify Rollout') {
            steps {
                sh """
                    kubectl rollout status deployment/${HELM_RELEASE}-app \
                        -n ${NAMESPACE} --timeout=3m
                    kubectl get pods -n ${NAMESPACE}
                """
            }
        }
    }

    post {
        failure {
            sh "helm rollback ${HELM_RELEASE} -n ${NAMESPACE} || true"
            echo "Deployment failed — rolled back to previous release"
        }
        always {
            sh "docker rmi ${IMAGE_NAME}:${IMAGE_TAG} || true"
            cleanWs()
        }
    }
}

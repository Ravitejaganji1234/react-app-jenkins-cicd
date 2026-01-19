pipeline {
    agent any

    environment {
        # ACR info
        ACR_NAME = "myacr"
        IMAGE_NAME = "react-app"
        IMAGE_TAG = "latest"
        ACR_LOGIN_SERVER = "${env.ACR_NAME}.azurecr.io"

        # Azure App Service info
        APP_SERVICE_NAME = "my-react-app"
        RESOURCE_GROUP = "my-resource-group"

        # Jenkins credentials IDs
        AZURE_CREDENTIALS_ID = "azure-service-principal"
    }

    stages {
        stage('Checkout') {
            steps {
                checkout scm
            }
        }

        stage('Build React App') {
            steps {
                echo "Building React App..."
                sh 'npm install'
                sh 'npm run build'
            }
        }

        stage('Build Docker Image') {
            steps {
                script {
                    sh """
                        docker build -t ${ACR_LOGIN_SERVER}/${IMAGE_NAME}:${IMAGE_TAG} .
                    """
                }
            }
        }

        stage('Login to ACR') {
            steps {
                withCredentials([usernamePassword(credentialsId: "${AZURE_CREDENTIALS_ID}", usernameVariable: 'AZ_USER', passwordVariable: 'AZ_PASS')]) {
                    sh "echo $AZ_PASS | docker login ${ACR_LOGIN_SERVER} -u $AZ_USER --password-stdin"
                }
            }
        }

        stage('Push Docker Image') {
            steps {
                sh "docker push ${ACR_LOGIN_SERVER}/${IMAGE_NAME}:${IMAGE_TAG}"
            }
        }

        stage('Deploy to Azure App Service') {
            steps {
                withCredentials([file(credentialsId: "${AZURE_CREDENTIALS_ID}", variable: 'AZ_CREDS')]) {
                    sh """
                        az login --service-principal -u $(jq -r .clientId $AZ_CREDS) -p $(jq -r .clientSecret $AZ_CREDS) --tenant $(jq -r .tenantId $AZ_CREDS)
                        az webapp config container set --name ${APP_SERVICE_NAME} --resource-group ${RESOURCE_GROUP} --docker-custom-image-name ${ACR_LOGIN_SERVER}/${IMAGE_NAME}:${IMAGE_TAG} --docker-registry-server-url https://${ACR_LOGIN_SERVER}
                    """
                }
            }
        }
    }

    post {
        always {
            echo 'Cleaning up Docker images...'
            sh "docker rmi ${ACR_LOGIN_SERVER}/${IMAGE_NAME}:${IMAGE_TAG} || true"
        }
        success {
            echo 'Deployment completed successfully!'
        }
        failure {
            echo 'Deployment failed!'
        }
    }
}

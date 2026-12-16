pipeline {
    agent any

    stages {
        stage('Checkout') {
            steps {
                checkout scm
            }
        }

        stage('Build JAR') {
            steps {
                sh '''
                    curl -fsSL https://repo.maven.apache.org/maven2/org/apache/maven/apache-maven/3.9.9/apache-maven-3.9.9-bin.tar.gz -o maven.tar.gz
                    tar -xzf maven.tar.gz
                    ./apache-maven-3.9.9/bin/mvn -f webapp/pom.xml clean package -DskipTests
                '''
                archiveArtifacts artifacts: 'webapp/target/*.jar', fingerprint: true
            }
        }

        stage('Push to Nexus') {
            steps {
                withCredentials([usernamePassword(
                    credentialsId: 'nexus-creds',
                    usernameVariable: 'NEXUS_USER',
                    passwordVariable: 'NEXUS_PASSWORD'
                )]) {
                    sh '''
                        curl --fail --show-error -u "$NEXUS_USER:$NEXUS_PASSWORD" \
                        --upload-file webapp/target/kubernetes-webapp-1.0.0.jar \
                        http://nexus:8081/repository/webapp-releases/kubernetes-webapp-1.0.0.jar
                    '''
                }
            }
        }
    }
}

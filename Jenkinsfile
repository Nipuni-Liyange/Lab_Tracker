pipeline {
    agent { label 'rootless-docker' }

    options {
        disableConcurrentBuilds()
    }

    triggers {
        pollSCM('H/5 * * * *')
    }

    stages {
set -eu
set +x
export DOCKER_HOST="$(docker context inspect "$(docker context show)" --format '{{.Endpoints.docker.Host}}')"
export DOCKER_CONFIG="$(mktemp -d)"        stage('Checkout') {
            steps {
                git branch: 'Nipuni',
                    url: 'https://github.com/Nipuni-Liyange/Lab_Tracker.git'
            }
        }
        stage('Backend Tests') {
            steps {
                sh '''
                    set -eu
                    NET="labtracker-ci-${BUILD_NUMBER}"
                    DB="labtracker-db-${BUILD_NUMBER}"

                    trap 'docker rm -f "$DB" >/dev/null 2>&1 || true; docker network rm "$NET" >/dev/null 2>&1 || true' EXIT

                    docker network create "$NET"
                    docker run -d --name "$DB" --network "$NET" mongo:7
                    READY=0
                    for i in $(seq 1 30); do
                        if docker exec "$DB" mongosh --quiet --eval 'db.adminCommand({ping:1}).ok' 2>/dev/null | grep -qx 1; then
                            READY=1
                            break
                        fi
                        sleep 2
                    done
                    test "$READY" -eq 1
                    docker run --rm --network "$NET" -e "TEST_MONGODB_URI=mongodb://$DB:27017" -v "$WORKSPACE/server:/source:ro" node:22 sh -c 'mkdir -p /tmp/lab-server && tar -C /source --exclude=node_modules --exclude=.env -cf - . | tar -C /tmp/lab-server -xf - && cd /tmp/lab-server && npm ci && npm test'
                '''
            }
        }
        stage('Frontend Checks') {
            steps {
                sh '''
                    docker run --rm -v "$WORKSPACE/client:/source:ro" node:22 sh -c 'mkdir -p /tmp/lab-client && tar -C /source --exclude=node_modules -cf - . | tar -C /tmp/lab-client -xf - && cd /tmp/lab-client && npm ci && npm run lint && npm run build'
                '''
            }
        }
        stage('Docker Build') {
            steps {
                sh '''
                    docker build -t labtracker-ci-server:$BUILD_NUMBER ./server
                    docker build -t labtracker-ci-client:$BUILD_NUMBER ./client
                '''
            }
        }
        stage('Push Docker Hub') {
            steps {
                withCredentials([usernamePassword(credentialsId: 'dockerhub-credintials', usernameVariable: 'DH_USER', passwordVariable: 'DH_TOKEN')]) {
                    sh '''
                        set -eu
                        set +x
                        export set -eu
set +x
export DOCKER_HOST="$(docker context inspect "$(docker context show)" --format '{{.Endpoints.docker.Host}}')"
export DOCKER_CONFIG="$(mktemp -d)"DOCKER_CONFIG="$(mktemp -d)"
                        trap 'rm -rf "$DOCKER_CONFIG"' EXIT
                        printf '%s' "$DH_TOKEN" | docker login -u "$DH_USER" --password-stdin
                        docker tag "labtracker-ci-server:$BUILD_NUMBER" "nipuniliyanage/labtracker-server:ci-$BUILD_NUMBER"
                        docker tag "labtracker-ci-client:$BUILD_NUMBER" "nipuniliyanage/labtracker-client:ci-$BUILD_NUMBER"
                        docker push "nipuniliyanage/labtracker-server:ci-$BUILD_NUMBER"
                        docker push "nipuniliyanage/labtracker-client:ci-$BUILD_NUMBER"
                    '''
                }
            }
        }
        stage('Deploy Azure VM') {
            steps {
                withCredentials([sshUserPrivateKey(credentialsId: 'azure-vm-ssh', keyFileVariable: 'AZURE_KEY')]) {
                    sh '''
                        set -eu
                        ssh -i "$AZURE_KEY" -o BatchMode=yes -o StrictHostKeyChecking=yes azureuser@4.247.129.140 \
                            "cd /home/azureuser/labtracker-deploy && \
                             sudo env LABTRACKER_TAG=ci-$BUILD_NUMBER docker compose pull server client && \
                             echo LABTRACKER_TAG=ci-$BUILD_NUMBER > .env && \
                             sudo docker compose up -d --no-deps server client && \
                             curl --retry 12 --retry-delay 5 --retry-all-errors -fsS http://127.0.0.1/api/health"
                    '''
                }
            }
        }
    }
}

pipeline {
    agent { label 'rootless-docker' }

    options {
        disableConcurrentBuilds()
    }

    triggers {
        pollSCM('H/5 * * * *')
    }

    stages {
        stage('Checkout') {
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
    }
}

pipeline {
    agent { label 'rootless-docker' }

    options {
        disableConcurrentBuilds()
    }

    triggers {
        pollSCM('H/5 * * * *')
    }

    stages {
        stage('Checkout') {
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
    }
}


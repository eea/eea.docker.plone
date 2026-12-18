pipeline {
  // One agent (one executor) for the whole build: no node() blocks inside the stages
  agent {
    node { label 'docker' }
  }

  environment {
    GIT_NAME = "eea.docker.plone"
    IMAGE_NAME = "eeacms/plone"
    // devel image built from devel/ and pushed as :latest on master; empty: none
    DEVEL_IMAGE = ''
    // seconds to wait for Plone to start before the first request
    START_WAIT = '15'
  }

  parameters {
    string(defaultValue: '', description: 'Run tests with GIT_BRANCH env enabled', name: 'TARGET_BRANCH')
  }

  stages {
    stage('Build & Test & Push') {
      environment {
        // Unique per build (job + branch + build number), so concurrent builds never share an image name
        TAG = BUILD_TAG.toLowerCase()
      }
      steps {
        script {
          // Final tag: git tag on tag builds, 'latest' on master, nothing to push otherwise
          def pushTag = ''
          if (env.TAG_NAME) {
            pushTag = env.TAG_NAME
          } else if (env.BRANCH_NAME == 'master') {
            pushTag = 'latest'
          }
          env.PUSH_TAG = pushTag
          try {
            sh '''docker build --pull -t ${IMAGE_NAME}:${TAG} .'''
            sh '''docker run -d --name=${TAG} ${IMAGE_NAME}:${TAG} fg'''
            sh '''docker run -i --rm --link=${TAG}:plone --name=${TAG}-test --entrypoint /plone/instance/bin/zopepy ${IMAGE_NAME}:${TAG} -c "from six.moves.urllib.request import urlopen; import time; time.sleep(${START_WAIT}); con = urlopen('http://plone:8080'); print(con.read())"'''
            // Fails the stage (and skips the push below) if tests fail
            sh '''./test/run.sh ${IMAGE_NAME}:${TAG}'''
            if (pushTag) {
              sh '''docker tag ${IMAGE_NAME}:${TAG} ${IMAGE_NAME}:${PUSH_TAG}'''
              docker.withRegistry('', 'eeajenkins') {
                docker.image("${IMAGE_NAME}:${pushTag}").push()
                if (pushTag == 'latest' && env.DEVEL_IMAGE) {
                  // devel/Dockerfile builds FROM ${IMAGE_NAME}:latest: the image just built and
                  // tested, used from the local image store (no pull)
                  sh '''docker build -t ${DEVEL_IMAGE}:latest devel/'''
                  docker.image("${DEVEL_IMAGE}:latest").push()
                }
              }
            }
          } finally {
            sh script: '''docker logs ${TAG}''', returnStatus: true
            sh script: '''docker stop ${TAG}''', returnStatus: true
            sh script: '''docker rm -v ${TAG}''', returnStatus: true
            sh script: '''docker rmi ${IMAGE_NAME}:${TAG}''', returnStatus: true
            if (pushTag) {
              sh script: '''docker rmi ${IMAGE_NAME}:${PUSH_TAG}''', returnStatus: true
              if (pushTag == 'latest' && env.DEVEL_IMAGE) {
                sh script: '''docker rmi ${DEVEL_IMAGE}:latest''', returnStatus: true
              }
            }
          }
        }
      }
    }

    stage('Release on tag creation') {
      when {
        buildingTag()
      }
      steps {
        withCredentials([string(credentialsId: 'eea-jenkins-token', variable: 'GITHUB_TOKEN'),  string(credentialsId: 'plone-trigger', variable: 'TRIGGER_MAIN_URL'), usernamePassword(credentialsId: 'jekinsdockerhub', usernameVariable: 'DOCKERHUB_USER', passwordVariable: 'DOCKERHUB_PASS')]) { //betterleaks:allow
          sh '''docker pull eeacms/gitflow; docker run -i --rm --name="$BUILD_TAG"  -e GIT_BRANCH="$BRANCH_NAME" -e GIT_NAME="$GIT_NAME" -e DOCKERHUB_REPO="$IMAGE_NAME" -e GIT_TOKEN="$GITHUB_TOKEN" -e DOCKERHUB_USER="$DOCKERHUB_USER" -e DOCKERHUB_PASS="$DOCKERHUB_PASS"  -e TRIGGER_MAIN_URL="$TRIGGER_MAIN_URL" -e DEPENDENT_DOCKERFILE_URL="eea/eea.docker.plonesaas/blob/master/Dockerfile eea/marine-backend/blob/develop/Dockerfile eea/msfd-backend/blob/develop/Dockerfile eea/freshwater-backend/blob/develop/Dockerfile" -e GITFLOW_BEHAVIOR="RUN_ON_TAG" eeacms/gitflow'''
        }
      }
    }
  }

  post {
    always {
      cleanWs(cleanWhenAborted: true, cleanWhenFailure: true, cleanWhenNotBuilt: true, cleanWhenSuccess: true, cleanWhenUnstable: true, deleteDirs: true)
    }
    changed {
      script {
        def details = """<h1>${env.JOB_NAME} - Build #${env.BUILD_NUMBER} - ${currentBuild.currentResult}</h1>
                         <p>Check console output at <a href="${env.BUILD_URL}/display/redirect">${env.JOB_BASE_NAME} - #${env.BUILD_NUMBER}</a></p>
                      """
        emailext(
        subject: '$DEFAULT_SUBJECT',
        body: details,
        attachLog: true,
        compressLog: true,
        recipientProviders: [[$class: 'DevelopersRecipientProvider'], [$class: 'CulpritsRecipientProvider']]
        )
      }
    }
  }
}

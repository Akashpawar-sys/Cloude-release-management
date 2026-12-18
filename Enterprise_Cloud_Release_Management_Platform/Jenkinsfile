pipeline {
  agent any
  options { timestamps(); disableConcurrentBuilds(); timeout(time:45,unit:'MINUTES') }
  parameters {
    string(name:'IMAGE_TAG', defaultValue:'', description:'Published immutable GHCR tag')
    choice(name:'ACTION', choices:['deploy','rollback'], description:'Release operation')
  }
  environment {
    REMOTE_USER='ubuntu'
    REMOTE_DIR='/opt/ecrmp'
    IMAGE_REPOSITORY='ghcr.io/OWNER/REPOSITORY'
  }
  stages {
    stage('Validate') {
      steps {
        script {
          if (!params.IMAGE_TAG?.trim()) error('IMAGE_TAG is required')
          if (!(params.IMAGE_TAG ==~ /^[A-Za-z0-9._-]+$/)) error('Invalid image tag')
        }
      }
    }
    stage('Release approval') {
      when { expression { params.ACTION == 'deploy' } }
      steps {
        timeout(time:15,unit:'MINUTES') {
          input message:"Approve ${env.IMAGE_REPOSITORY}:${params.IMAGE_TAG} for production?",
                ok:'Approve release', submitter:'release-managers'
        }
      }
    }
    stage('Deploy / rollback') {
      steps {
        withCredentials([
          sshUserPrivateKey(credentialsId:'ecrmp-ec2-ssh-key',keyFileVariable:'SSH_KEY',usernameVariable:'SSH_USER'),
          string(credentialsId:'ecrmp-ghcr-read-token',variable:'GHCR_TOKEN')
        ]) {
          script {
            def cmd = params.ACTION == 'deploy' ?
              "sudo env IMAGE_REPOSITORY='${env.IMAGE_REPOSITORY}' /opt/ecrmp/scripts/deploy.sh '${params.IMAGE_TAG}'" :
              "sudo /opt/ecrmp/scripts/rollback.sh"
            sh """
              set -euo pipefail
              chmod 600 "$SSH_KEY"
              printf '%s' "$GHCR_TOKEN" | ssh -i "$SSH_KEY" -o StrictHostKeyChecking=yes ${env.REMOTE_USER}@${env.EC2_HOST} 'sudo docker login ghcr.io -u ${env.GHCR_USER} --password-stdin'
              ssh -i "$SSH_KEY" -o StrictHostKeyChecking=yes ${env.REMOTE_USER}@${env.EC2_HOST} '${cmd}'
            """
          }
        }
      }
    }
    stage('Post-release validation') {
      steps {
        withCredentials([sshUserPrivateKey(credentialsId:'ecrmp-ec2-ssh-key',keyFileVariable:'SSH_KEY',usernameVariable:'SSH_USER')]) {
          sh """ssh -i "$SSH_KEY" -o StrictHostKeyChecking=yes ${env.REMOTE_USER}@${env.EC2_HOST} 'curl --fail --silent http://127.0.0.1:8080/health'"""
        }
      }
    }
  }
  post { success { echo 'Release operation successful' }; failure { echo 'Release failed; inspect logs and deployment status' } }
}

# Jenkins setup
Install Pipeline, Git, Credentials Binding and Workspace Cleanup plugins. Use a separate Jenkins controller/agent from the app EC2 host.

Create credentials:
- `ecrmp-ec2-ssh-key`: SSH Username with private key, username `ubuntu`.
- `ecrmp-ghcr-read-token`: Secret text containing a GitHub PAT with `read:packages`.

Set Jenkins environment variables: `EC2_HOST`, `GHCR_USER`, and `IMAGE_REPOSITORY=ghcr.io/owner/repository` (lowercase). Configure the `release-managers` group for approval in Jenkins authorization. Add the verified EC2 host fingerprint to the Jenkins agent's `known_hosts`; do not disable strict host-key checking.

Create a Pipeline job from SCM, point to this repository and set Script Path to `Jenkinsfile`. Run with `IMAGE_TAG=sha-...` and `ACTION=deploy`. Use `ACTION=rollback` for manual rollback.

# Enterprise Cloud Release Management Platform (ECRMP)
Advanced DevOps portfolio project: GitHub Actions CI, Jenkins release approvals, Docker, GHCR, AWS EC2, Docker Compose, Prometheus and Grafana.

> Portfolio/reference implementation, not a certified production platform. Review SECURITY.md and validate in a non-production AWS account first.

## Goals
- Run automated tests and publish versioned container images.
- Separate CI from controlled production release execution.
- Add a human approval gate, deployment validation and rollback.
- Monitor application operations with Prometheus/Grafana.
- Demonstrate release governance, access control and troubleshooting.

## Architecture
```mermaid
flowchart TD
 D[Developer] --> G[GitHub]
 G --> A[GitHub Actions CI]
 A --> T[Unit tests]
 T --> B[Docker build and publish]
 B --> R[GHCR]
 R --> J[Jenkins release pipeline]
 M[Release manager] -->|Manual approval| J
 J -->|SSH| E[AWS EC2 Ubuntu]
 E --> C[Docker Compose]
 C --> APP[Flask app]
 APP --> P[Prometheus]
 P --> F[Grafana]
 APP --> H[Health validation]
 H -->|Failure| RB[Rollback]
```

## Flow
1. Push to `main` or tag a release.
2. GitHub Actions installs dependencies, runs unit tests and publishes an image to GHCR.
3. Start Jenkins with the immutable image tag (`sha-<12-char-sha>` or `v1.0.0`).
4. Jenkins requests release-manager approval.
5. After approval, Jenkins SSHes to EC2 and runs deployment.
6. The EC2 script pulls the image, deploys it and checks `/health`.
7. If health validation fails, the script attempts to restore the previous image.
8. Prometheus scrapes `/metrics`; Grafana visualizes telemetry.

## Repository structure
- `app/`: Flask app, Dockerfile, requirements and unit tests
- `.github/workflows/ci.yml`: GitHub Actions CI and GHCR publishing
- `Jenkinsfile`: approval, deploy and rollback pipeline
- `scripts/`: EC2 setup, deployment, rollback and validation
- `monitoring/`: Prometheus and Grafana provisioning
- `AWS_DEPLOYMENT.md`, `JENKINS_SETUP.md`, `SECURITY.md`, `TROUBLESHOOTING.md`

## Local run
```bash
python -m venv .venv
source .venv/bin/activate
pip install -r app/requirements.txt
cd app && python -m unittest -v
python app.py
```
Open `http://127.0.0.1:8080/health`.

## Local Docker test
```bash
docker build -f app/Dockerfile -t ecrmp:local .
docker run --rm -p 8080:8080 -e APP_VERSION=local ecrmp:local
curl http://127.0.0.1:8080/health
```

## Setup
- GitHub repository with Actions enabled and package publishing allowed.
- AWS Ubuntu 24.04 EC2 instance.
- Jenkins controller/agent with Pipeline, Git and Credentials Binding.
- Docker Compose plugin on EC2.
- SSH from Jenkins to EC2; host key pinned in `known_hosts`.

Follow `AWS_DEPLOYMENT.md` and `JENKINS_SETUP.md` for detailed setup.

## Jenkins configuration
Credentials:
- `ecrmp-ec2-ssh-key`: SSH private key, username `ubuntu`.
- `ecrmp-ghcr-read-token`: PAT with `read:packages`.

Environment variables: `EC2_HOST`, `GHCR_USER`, `IMAGE_REPOSITORY=ghcr.io/owner/repository`. Configure `release-managers` as the allowed approval group. Never disable host-key checking.

## Monitoring
Enable the `monitoring` Compose profile after setting a strong Grafana password in `.env`:
```bash
sudo docker compose --env-file .env --profile monitoring up -d
```
Use SSH tunnel for Grafana: `ssh -L 3000:127.0.0.1:3000 ubuntu@EC2_HOST`. Do not expose 3000/9090 publicly.

## Security
See `SECURITY.md`: least privilege, secret storage, restricted ingress, immutable tags, branch protection, image scanning, approval audit trail and TLS.

## Rollback
The deployment script attempts automatic rollback after failed health validation. Manual rollback is `sudo bash /opt/ecrmp/scripts/rollback.sh`. Ensure a previous successful image is present before relying on this path.

## Interview topics
- CI/CD separation and release governance
- Human approval and segregation of duties
- Immutable image tags and traceability
- Health checks, rollback and deployment risk reduction
- IAM, SSH key handling and network segmentation
- Monitoring, incident response and troubleshooting

## Production hardening backlog
Add image scanning, SBOM/signing, TLS reverse proxy, blue/green deployment, durable audit logs, SSM access, resource limits, log retention, backups, alert routing and integration tests before production use.

## Resume entry (only after you build and validate it)
**Enterprise Cloud Release Management Platform | AWS EC2, Jenkins, GitHub Actions, Docker, Prometheus, Grafana**
- Built a GitHub Actions CI workflow to run unit tests and publish versioned Docker images to GHCR.
- Implemented Jenkins release orchestration with manual approval, SSH-based EC2 deployment and post-release health checks.
- Developed deployment and rollback scripts and configured Prometheus/Grafana monitoring.
- Applied restricted network access, credential management and release traceability practices.

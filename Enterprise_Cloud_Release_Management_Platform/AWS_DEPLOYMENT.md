# AWS EC2 deployment
1. Provision Ubuntu 24.04 EC2. Allow SSH (22) only from admin/Jenkins IPs. Do not expose 8080, 9090 or 3000 publicly.
2. Copy/clone the repository and run `sudo bash scripts/install-ec2.sh`.
3. Bootstrap `/opt/ecrmp` with `sudo bash scripts/bootstrap-ec2.sh https://github.com/OWNER/REPOSITORY.git`.
4. Authenticate to GHCR using a PAT with `read:packages`: `echo "$GHCR_TOKEN" | sudo docker login ghcr.io -u USERNAME --password-stdin`.
5. Deploy an immutable image tag: `sudo IMAGE_REPOSITORY=ghcr.io/OWNER/REPOSITORY bash /opt/ecrmp/scripts/deploy.sh sha-<commit>`.
6. Validate: `curl http://127.0.0.1:8080/health`, `sudo docker compose --env-file /opt/ecrmp/.env -f /opt/ecrmp/docker-compose.yml ps`.
7. Configure a strong `GRAFANA_ADMIN_PASSWORD` in `/opt/ecrmp/.env`; then run `sudo docker compose --env-file .env --profile monitoring up -d` from `/opt/ecrmp`.
8. Access Grafana safely with `ssh -L 3000:127.0.0.1:3000 ubuntu@EC2_HOST`, then browse `http://127.0.0.1:3000`.
9. Manual rollback: `sudo bash /opt/ecrmp/scripts/rollback.sh`.

For a private repo, use a deploy key or SSM-based bootstrap rather than embedding credentials in a clone URL. Consider SSM Session Manager instead of public SSH. Use an IAM instance profile with least privilege; this project itself needs no broad AWS API permissions.

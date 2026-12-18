# Troubleshooting
| Symptom | Checks |
|---|---|
| GHCR push denied | Workflow `packages: write`, package permissions, repository linkage |
| GHCR pull denied | PAT `read:packages`, package access, correct lowercase image name |
| Jenkins SSH denied | EC2 user/key, security group source IP, key permissions |
| Host key error | Verify fingerprint out of band; update trusted `known_hosts`; do not disable checking |
| APP_IMAGE missing | Check `/opt/ecrmp/.env` and Compose `--env-file` |
| App unhealthy | `docker logs ecrmp-app`, `docker compose ps`, curl `/health` |
| Grafana cannot query Prometheus | Monitoring profile running; datasource URL `http://prometheus:9090` |
| Approval timeout | Check Jenkins `release-managers` group and permissions |
| No rollback image | Ensure at least one prior successful release exists before testing rollback |

Useful commands:
```bash
sudo docker compose --env-file /opt/ecrmp/.env -f /opt/ecrmp/docker-compose.yml ps
sudo docker logs --tail=200 ecrmp-app
sudo docker inspect ecrmp-app --format '{{json .State.Health}}'
df -h; free -m
sudo journalctl -u docker --since "30 minutes ago"
```

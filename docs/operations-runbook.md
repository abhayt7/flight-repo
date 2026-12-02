# Operations runbook

## First-response commands

```bash
kubectl get nodes
kubectl get pods -n flight-reservation -o wide
kubectl get deploy,svc,ingress,hpa -n flight-reservation
kubectl get events -n flight-reservation --sort-by=.lastTimestamp
kubectl describe pod <pod-name> -n flight-reservation
kubectl logs <pod-name> -n flight-reservation --all-containers --tail=200
kubectl logs <pod-name> -n flight-reservation --previous
```

## Common failure patterns

| Symptom | First checks | Likely action |
|---|---|---|
| `ImagePullBackOff` | Image URI/tag, ECR repo, node role ECR read permissions | Correct immutable tag/repository; verify node IAM role |
| `CrashLoopBackOff` | Current and previous logs, env vars, JVM exit | Fix config/secret/migration; roll back image if release regression |
| `Readiness probe failed` | `/actuator/health/readiness`, DB connectivity, startup time | Fix dependency/config; tune startup probe rather than masking failures |
| `OOMKilled` | Pod limits, memory graphs, JVM memory | Profile memory; set `MaxRAMPercentage`; right-size requests/limits |
| `502/504` | Ingress controller logs, Service endpoints, backend readiness | Verify service selector/port, endpoints and API logs |
| HPA does not scale | `kubectl top pods`, Metrics Server, CPU requests | Install Metrics Server and set requests/limits |
| DB connection refused | RDS endpoint, SG ingress, private routing, DNS, secret | Check DB availability and security group; rotate/update secret safely |
| Check-in returns 401 | Authorization header, JWT signature/expiry, same `JWT_SECRET` | Confirm both backend services share the exact same signing key |

## Deployment rollback

```bash
helm history reservation -n flight-reservation
helm rollback reservation <REVISION> -n flight-reservation --wait
kubectl rollout status deployment/reservation -n flight-reservation
```

For Argo CD GitOps, prefer reverting the image-tag commit in the GitOps repository rather than manually changing the cluster.

## Database backup and recovery

- Enable and verify automated RDS backups and retention.
- Create a manual snapshot before destructive schema changes.
- Test point-in-time recovery and restore to a separate DB instance.
- Validate application compatibility against the restored database before cutover.
- Never claim backup success until a restore test has been completed.

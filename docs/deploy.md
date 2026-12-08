## Deployment checklist

| Service | Owner | Status | p99 latency |
|---|---|---|---|
| auth-gateway | identity | healthy | 88ms |
| billing-ledger | payments | degraded | 1200ms |
| search | discovery | healthy | 30ms |

1. Freeze the **release branch**
1. Run `make test` on CI
1. Tag the release

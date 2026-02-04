# Phase 2: Load Balancing

Multiple instances of the Django app run behind an **Nginx** load balancer. Traffic to `http://localhost:8000` is distributed across the app containers.

## Architecture

```
                    ┌─────────────┐
  Browser ─────────►│   Nginx     │  (port 8000 → 80)
                    │ Load Balancer│
                    └──────┬──────┘
                           │
         ┌─────────────────┼─────────────────┐
         ▼                 ▼                  ▼
   ┌──────────┐      ┌──────────┐      ┌──────────┐
   │  web1    │      │  web2    │      │  web3    │
   │  :5005   │      │  :5005   │      │  :5005   │
   └──────────┘      └──────────┘      └──────────┘
```

- **Nginx**: Listens on port 8000 (host), forwards to upstream `django_backend`.
- **Upstream**: `web1`, `web2`, `web3` (round-robin / least_conn).
- **App instances**: No ports published to the host; only Nginx is exposed.

## Run

```bash
# Stop any existing single-container stack
docker-compose -f docker-compose.yml down

# Build and start (3 app instances + Nginx)
docker-compose up --build -d

# Check
docker-compose ps
curl -s -o /dev/null -w "%{http_code}" http://localhost:8000/
```

Open **http://localhost:8000** — each request can be served by a different app instance.

## Scaling (add more instances)

1. Add a new service in `docker-compose.yml` (e.g. `web4`) with the same `build`, `environment`, `entrypoint`, `command`, and `networks` as `web1`.
2. In `nginx/loadbalancer.conf`, add a line in the `upstream django_backend` block:
   ```nginx
   server web4:5005;
   ```
3. Add `web4` to Nginx’s `depends_on` in `docker-compose.yml`.
4. Run:
   ```bash
   docker-compose up -d
   ```

## Useful commands

| Command | Description |
|--------|-------------|
| `docker-compose ps` | List all containers (nginx + web1, web2, web3) |
| `docker-compose logs -f nginx` | Nginx logs |
| `docker-compose logs -f web1` | Logs for one app instance |
| `docker-compose down` | Stop and remove containers |

## Single-container mode (Phase 1)

To run without the load balancer (one app, one container), use the single-service compose file if you keep one, or temporarily remove the `nginx` service and use one `web` service with `ports: - "8000:5005"`.

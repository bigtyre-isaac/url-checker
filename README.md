# URL Checker

Periodically checks URLs and displays their status in a Flask dashboard, with JSON and Prometheus endpoints. A URL is considered up when its request returns HTTP 200; requests time out after 5 seconds.

## Setup

Requires Docker with Docker Compose.

The image uses Python 3.15.2 on Debian Trixie. Python dependencies are pinned in `requirements.txt`; update those versions and rebuild the image when upgrading libraries.

1. Edit `docker-compose.yml` to set the URLs to monitor using `URL_1`, `URL_2`, and additional `URL_` environment variables.
2. From the project directory, build and start the service:

   ```sh
   docker compose up --build -d
   ```

## Usage

- Dashboard: <http://localhost:5000/>
- JSON status: <http://localhost:5000/status>
- Prometheus metrics: <http://localhost:5000/metrics> (`url_response_success`: 1 = up, 0 = down)

Configuration in `docker-compose.yml`:

| Variable | Purpose | Default |
| --- | --- | --- |
| `URL_*` | URLs to check | None |
| `CHECK_INTERVAL` | Seconds to wait between check cycles | `10` |
| `USER_AGENT` | User-Agent header sent with all URL checks | `bigtyre-url-checker/1.0` |
| `LOG_LEVEL` | Logging verbosity | `INFO` |
| `BASE_PATH` | Base path used by the dashboard template | `/` |

After changing configuration, run `docker compose up -d` to recreate the service.

View logs or stop the service:

```sh
docker compose logs -f
docker compose down
```

Status is stored in `/app/data/status.json` in the Docker volume named `data` by Compose and persists when the service is stopped.

The image runs as UID/GID `10001:10001`. Compose drops all Linux capabilities, prevents privilege escalation, and makes the root filesystem read-only. Only the status volume and a temporary, memory-backed `/tmp` are writable.

When upgrading an existing root-owned data volume, adjust its ownership once before starting the service:

```sh
docker compose run --rm --no-deps --user 0:0 --cap-add CHOWN --entrypoint sh web -c 'chown 10001:10001 /app/data; for f in /app/data/status.json /app/data/status.json.lock; do if [ -e "$f" ]; then chown 10001:10001 "$f"; fi; done'
```

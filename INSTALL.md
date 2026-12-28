# Installing Encode Arabic on a server

For the administrator. You do not need to know the code. Needed: Ubuntu with Docker Engine and the Compose plugin
([instructions](https://docs.docker.com/engine/install/ubuntu/)), 1 GB of free memory, 1 GB of disk.
There is no database and nothing to back up.

## Install

    sudo mkdir -p /opt/encode-arabic && cd /opt/encode-arabic
    sudo curl -fO https://raw.githubusercontent.com/otakar-smrz/encode-arabic/master/deploy/compose.yaml
    sudo docker compose up -d

Check: `sudo docker compose ps` says `healthy` within a minute, and
`curl -I http://127.0.0.1:8081/cgi-bin/encode/index.fcgi` answers `200`. It starts again by itself after a reboot.

## Make it public

The service listens only on the machine itself, port 8081. Forward these two paths from your HTTPS web server.

Apache (`a2enmod proxy proxy_http`):

    ProxyPass /encode/         http://127.0.0.1:8081/encode/
    ProxyPass /cgi-bin/encode/ http://127.0.0.1:8081/cgi-bin/encode/

nginx:

    location /encode/         { proxy_pass http://127.0.0.1:8081; }
    location /cgi-bin/encode/ { proxy_pass http://127.0.0.1:8081; }

## Look after it

| Task | Command, in `/opt/encode-arabic` |
|---|---|
| Update | `sudo docker compose pull && sudo docker compose up -d` |
| Logs | `sudo docker compose logs --tail 100` |
| Restart | `sudo docker compose restart` |
| Remove | `sudo docker compose down` |

Run the update monthly, by hand or from cron: it also brings the security updates of the system inside the container.

The REST API answers under `/encode/servant/api/v1/` and `/encode/scotty/api/v1/`. It runs as a second service, `api`,
which needs about 50 MB of memory. If it is not wanted, delete its part of `compose.yaml` and run
`sudo docker compose up -d --remove-orphans`. If you installed version 1.4.0 or older, download `compose.yaml` again to get it.

Settings go to a file `.env` next to `compose.yaml`: `BIND=127.0.0.1:9000` changes the port, and `VERSION=<tag>` pins
a release or returns to an earlier one.

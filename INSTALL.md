# Installing Encode Arabic

There is nothing to compile: Docker downloads the image that GitHub has built and tested.
Choose [your own computer](#on-your-own-computer) or [a server](#on-a-server).

## On your own computer

### Linux and macOS

With Docker installed, follow [Run it](README.md#run-it) in the README.

### Windows

Docker Desktop works, but larger companies need a paid subscription for it. Docker inside WSL, the Linux included in
Windows, is free. In PowerShell as administrator, then restart if asked:

    wsl --install -d Ubuntu-24.04

In the Ubuntu window:

    sudo apt update && sudo apt install -y docker.io docker-compose-v2 curl

For the web interface, continue there with [Install](#install) below, and open
<http://127.0.0.1:8081/cgi-bin/encode/index.fcgi> in your browser. Keep the Ubuntu window open while you use it.

For the command line, download one file in PowerShell. It finds Docker on Windows or in WSL by itself:

    curl.exe -fO https://raw.githubusercontent.com/otakar-smrz/encode-arabic/master/deploy/encode-arabic.cmd
    "iqra' ad-darsa" | .\encode-arabic recode tex buckwalter

If Arabic letters come out garbled, run this first in the same window:

    $OutputEncoding = [Console]::InputEncoding = [Console]::OutputEncoding = [Text.UTF8Encoding]::new($false)

### Update

    docker pull ghcr.io/otakar-smrz/encode-arabic

In WSL, put `sudo` before it. Then repeat `docker compose up -d` if you use the web interface.

## On a server

For the administrator. You do not need to know the code. Needed: Ubuntu with Docker Engine and the Compose plugin
([instructions](https://docs.docker.com/engine/install/ubuntu/)), 1 GB of free memory, 1 GB of disk.
There is no database and nothing to back up.

### Install

    sudo mkdir -p /opt/encode-arabic && cd /opt/encode-arabic
    sudo curl -fO https://raw.githubusercontent.com/otakar-smrz/encode-arabic/master/deploy/compose.yaml
    sudo docker compose up -d

Check: `sudo docker compose ps` says `healthy` within a minute, and
`curl -I http://127.0.0.1:8081/cgi-bin/encode/index.fcgi` answers `200`. It starts again by itself after a reboot.

### Make it public

The service listens only on the machine itself, port 8081. Forward these two paths from your HTTPS web server.

Apache (`a2enmod proxy proxy_http`):

    ProxyPass /encode/         http://127.0.0.1:8081/encode/
    ProxyPass /cgi-bin/encode/ http://127.0.0.1:8081/cgi-bin/encode/

nginx:

    location /encode/         { proxy_pass http://127.0.0.1:8081; }
    location /cgi-bin/encode/ { proxy_pass http://127.0.0.1:8081; }

### Look after it

| Task | Command, in `/opt/encode-arabic` |
|---|---|
| Update | `sudo docker compose pull && sudo docker compose up -d` |
| Logs | `sudo docker compose logs --tail 100` |
| Restart | `sudo docker compose restart` |
| Remove | `sudo docker compose down` |

Run the update monthly, by hand or from cron: it also brings the security updates of the system inside the container.

The REST API answers under `/encode/servant/api/` and `/encode/scotty/api/`. It runs as a second service, `api`,
which needs about 50 MB of memory. If it is not wanted, delete its part of `compose.yaml` and run
`sudo docker compose up -d --remove-orphans`. If you installed version 1.4.0 or older, download `compose.yaml` again to get it.

Settings go to a file `.env` next to `compose.yaml`: `BIND=127.0.0.1:9000` changes the port, and `VERSION=<tag>` pins
a release or returns to an earlier one.

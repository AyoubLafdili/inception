<div align="center">

# inception

**A small web infrastructure built with Docker: NGINX, WordPress and MariaDB, each in its own container.**

[![Docker](https://img.shields.io/badge/Docker-Compose-555555?style=flat-square)](#)
[![Base](https://img.shields.io/badge/Base-Debian-555555?style=flat-square)](#)
[![School](https://img.shields.io/badge/School-1337_·_42_Network-000000?style=flat-square)](#)
[![Status](https://img.shields.io/badge/Status-Completed-555555?style=flat-square)](#)

</div>

---

## 01 / Overview

`inception` is a solo project from the 1337 Common Core. The goal is to set up a complete WordPress website using Docker, where every service runs in its own container.

No ready-made images are used. Each image is built with its own Dockerfile from the penultimate stable Debian (`debian:oldstable`), and everything is started with Docker Compose inside a virtual machine.

**What it runs**

- **NGINX:** the only entry point, served over HTTPS (TLS 1.3)
- **WordPress + PHP-FPM:** the website
- **MariaDB:** the database
- **Bonus:** Redis cache, FTP server, Adminer, MailHog and a static resume site

## 02 / Objectives

- Understand containers, images, volumes and networks
- Write Dockerfiles from scratch instead of pulling ready-made images
- Connect several services with Docker Compose
- Keep passwords out of the code with Docker secrets
- Set up HTTPS with a TLS certificate
- Run each service properly as PID 1, with no hacks like `tail -f` or `sleep infinity`

## 03 / Technical Stack

| Technology | Purpose |
|:-----------|:--------|
| Docker / Docker Compose | Builds and runs the containers |
| Debian | Base image for every container |
| NGINX | HTTPS reverse proxy |
| WordPress + PHP-FPM 8.2 | Website and PHP runtime |
| WP-CLI | Installs and configures WordPress automatically |
| MariaDB | Database |
| OpenSSL | Self-signed TLS certificate |
| Make | Shortcuts for Compose commands |

## 04 / Project Structure

```text
inception/
├── Makefile
└── srcs/
    ├── docker-compose.yml
    └── requirements/
        ├── nginx/        # Dockerfile + nginx.conf
        ├── wordpress/    # Dockerfile + PHP-FPM config + setup script
        ├── mariadb/      # Dockerfile + server config + setup script
        └── bonus/
            ├── redis/
            ├── ftp/
            ├── adminer/
            ├── mailhog/
            └── site/     # Static resume page
```

## 05 / How It Works

```text
                 HTTPS :443
  browser ──────────────────▶ NGINX ──── FastCGI :9000 ───▶ WordPress ─── :3306 ───▶ MariaDB
                                 │                              │                      │
                                 └──── wordpress_files ─────────┘                     Db
                                         (volume)                                   (volume)
```

- **NGINX** listens on port 443 with TLS 1.3 only. It serves static files itself and sends PHP requests to WordPress.
- **WordPress** runs PHP-FPM. On startup, a script uses WP-CLI to download WordPress, create `wp-config.php`, install the site and add an admin user and an author.
- **MariaDB** creates the database user on startup from the secret password files.
- **Startup order:** health checks make NGINX wait for WordPress, and WordPress wait for MariaDB.
- **Data** lives in two volumes, one for the website files and one for the database, so it survives restarts.
- **Passwords** are never written in the code. They are read from Docker secrets at runtime.

**Bonus services**

| Service | Role | Port |
|:--------|:-----|:-----|
| Redis | Cache server, set in `wp-config.php` (`WP_REDIS_HOST`) | internal |
| FTP (vsftpd) | Access to the WordPress files | `21` |
| Adminer | Web UI for the database | `8080` |
| MailHog | Catches outgoing emails for testing (my service of choice) | `8025` |
| Static site | A resume page served by NGINX | `8081` |

## 06 / Installation

**Requirements:** a Linux virtual machine, Docker with the Compose plugin, `make`

**1. Clone**

```bash
git clone git@github.com:AyoubLafdili/inception.git
cd inception
```

**2. Create the data folders**

```bash
mkdir -p /home/alafdili/data/Wordpress /home/alafdili/data/DB
```

**3. Add the secrets** in `/home/alafdili/inception/secrets/` (git ignores these):

| File | Contents |
|:-----|:---------|
| `db_password.txt` | Database user password |
| `db_root_password.txt` | Database root password |
| `credentials.txt` | `WP_ADMIN_NAME`, `WP_ADMIN_PASSWD`, `WP_USER_NAME`, `WP_USER_PASSWD` |
| `ftp_credentials.txt` | `FTP_USER`, `FTP_PASSWORD` |

Each line in the credentials files uses the format `KEY = value`.

**4. Create `srcs/.env`** (also ignored by git) with these variables:

```text
DOMAIN_NAME  WEBSITE_TITLE  ADMIN_EMAIL
DB_HOST  DB_NAME  MYSQL_USER
DB_PASSWD_FILE  DB_ROOT_PASSWD_FILE  CREDENTIALS_FILE
FTP_USER  FTP_CREDINTIALS_FILE
```

The `*_FILE` variables point to the secrets inside the containers, for example `/run/secrets/db_password`.

**5. Point the domain to your machine**

```bash
echo "127.0.0.1 alafdili.42.fr" | sudo tee -a /etc/hosts
```

## 07 / Usage

| Command | Action |
|:--------|:-------|
| `make` | Builds the images and starts all containers |
| `make build` | Builds the images only |
| `make clean` | Stops the containers, removes volumes and images |
| `make fclean` | Runs `docker system prune` |

Then open:

- `https://alafdili.42.fr`: the WordPress site (the certificate is self-signed, so the browser will warn you)
- `http://localhost:8080`: Adminer
- `http://localhost:8025`: MailHog
- `http://localhost:8081`: the resume site

## 08 / Testing

There are no automated tests. The setup can be checked by hand:

- `docker ps` shows every container running
- The site only answers over HTTPS on port 443
- Data is still there after `docker compose down` and `up`
- A container restarts on its own if it crashes (`restart: always`)

## 09 / Challenges

- **Startup order:** WordPress fails if MariaDB isn't ready yet. Health checks with `depends_on: condition: service_healthy` fixed this.
- **Keeping secrets safe:** passwords go through Docker secrets and are read from files at runtime, never from the image.
- **Containers that exit:** each service must run in the foreground as the main process (`daemon off`, `--nodaemonize`, `exec`) or the container stops.

## 10 / Resources

**Official documentation**, my main reference for writing the Dockerfiles and the Compose file:

- [Docker documentation](https://docs.docker.com/)
- [Dockerfile reference](https://docs.docker.com/reference/dockerfile/)
- [Compose file reference](https://docs.docker.com/reference/compose-file/)

**Books** used to learn the concepts:

- *Learn Docker in a Month of Lunches* by Elton Stoneman, the main book
- *Docker Deep Dive* by Nigel Poulton, as an alternative

**Services:**

- [NGINX documentation](https://nginx.org/en/docs/)
- [WP-CLI commands](https://developer.wordpress.org/cli/commands/)
- [MariaDB documentation](https://mariadb.com/kb/en/documentation/)

## 11 / Author

<img src="https://images.weserv.nl/?url=github.com/AyoubLafdili.png&w=96&h=96&fit=cover&mask=circle" width="32" align="center" alt=""> &nbsp;**Ayoub Lafdili** · 1337 Coding School · 42 Network

[@AyoubLafdili](https://github.com/AyoubLafdili)

---

<div align="center">

<sub>inception · 1337 Coding School · 42 Network</sub>

</div>

# FusionAuth Free Cloud

The account app for FusionAuth Free Cloud. Users register and log in with FusionAuth, then manage their Free Cloud
instance.

## Running locally

Start FusionAuth:

```bash
cd src/main/fusionauth
cp .env.template .env
docker compose up -d
```

Start the app from the root of the project:

```bash
latte run
```

| What                | Where                        |
|---------------------|------------------------------|
| App                 | http://localhost:8080        |
| FusionAuth          | http://localhost:9017        |
| FusionAuth admin    | `admin@fusionauth.io` / `password` |
| Ordinary user       | `test@fusionauth.io` / `password`  |

To apply a kickstart change, recreate FusionAuth with `docker compose down -v && docker compose up -d`.

## Targets

| Task                     | Command        |
|--------------------------|----------------|
| Compile and JAR          | `latte build`  |
| Run the tests            | `latte test` (FusionAuth must be running) |
| Run the web server       | `latte run`    |
| Build `build/bundle`     | `latte bundle` |

## Docker image

```bash
latte bundle
docker build -t fusionauth-free-cloud .
```

The image reads its settings from environment variables:

| Variable                  | Setting                   |
|---------------------------|---------------------------|
| `FUSIONAUTH_ISSUER`       | `fusionauth.issuer`       |
| `FUSIONAUTH_CLIENTID`     | `fusionauth.clientId`     |
| `FUSIONAUTH_CLIENTSECRET` | `fusionauth.clientSecret` |

## Configuration

Settings are read in this order:

1. Environment variables
2. `~/.config/latte/fusionauth-free-cloud/config.properties`
3. `src/main/resources/config.properties`

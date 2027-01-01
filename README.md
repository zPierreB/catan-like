# catan-like

Making a catan in ruby/react with microservices

The roadmap and decision log are in [PLAN.md](PLAN.md) (in French).

| App | Role | Address in development |
|---|---|---|
| `front` | React interface | http://localhost:5173 |
| `parties_api` | Players, games and rules | http://localhost:3000 |
| `classement_service` | Results and ranking | http://localhost:3001 |

## Getting started

You need [Docker](https://docs.docker.com/engine/install/) with Compose. Ruby and Node are not required on your machine.

```bash
git clone https://github.com/zPierreB/catan-like.git
cd catan-like
docker compose up
```

The first start takes a few minutes. Then open http://localhost:5173: the page shows whether both services respond.

On Linux, containers write files as uid 1000, the usual id of the first user account. Run `id -u` to check yours.

## Everyday commands

Service names use dashes: `front`, `parties-api`, `classement-service`.

| Command | What it does |
|---|---|
| `docker compose up` | Start everything, `Ctrl + C` to stop |
| `docker compose up --build` | Same, after rebuilding the images. Needed when a `Gemfile` or a `Dockerfile.dev` changes |
| `docker compose ps` | List the running containers |
| `docker compose logs -f front` | Follow the logs of one service |
| `docker compose restart front` | Restart one service. Needed when `package.json` changes, or when Vite ignores a setting after a branch change |
| `docker compose exec parties-api bin/rails console` | Run a command inside a running container |
| `docker compose down` | Stop and remove the containers. The code and the databases are kept |

## Tests and checks

The CI runs these on every pull request. To run them yourself while the containers are up:

```bash
# Rails, same commands for classement-service
docker compose exec parties-api bin/rails test
docker compose exec parties-api bin/rubocop
docker compose exec parties-api bin/brakeman
docker compose exec parties-api bin/bundler-audit

# Front
docker compose exec front npm test
docker compose exec front npm run lint
docker compose exec front npm run build
```

# OpenClaw Docker

Run [OpenClaw](https://openclaw.ai/) with Docker

## Requisitos

- Docker Engine + Compose v2

## Instalacao

```bash
# 1. Faça uma copia do arquivo '.env.example'
cp .env.example .env

# 2. Setup (build + config)
docker compose run --rm openclaw

# 3. Gateway
docker compose up -d
docker compose logs -f 

# 4. Dashboard link token Dashboard
./post-setup.sh

# 5. Dashboard
http://127.0.0.1:18789/?token=<SEU_TOKEN>
```

## Comandos uteis

| Comando | O que faz |
|---------|-----------|
| `docker compose up -d` | Inicia o gateway |
| `docker compose down` | Para o gateway |
| `docker compose logs -f` | Acompanha os logs |
| `./post-setup.sh` | Mostra o link do dashboard |
| `docker compose down -v` | Reset completo (apaga config) |

## Problemas comuns

**Primeiro `docker compose up -d` nao funciona?**
Na primeira vez, use `docker compose run --rm openclaw` para fazer o setup interativo.

**Dashboard retorna erro 401?**
Execute `./post-setup.sh` para sincronizar o token.

**Quer comecar do zero?**
```bash
docker compose down -v
./post-setup.sh
```

Fonte: 
```bash
https://openclaw.ai/
```bash
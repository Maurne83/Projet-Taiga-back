# taiga-back

Backend de la plateforme Taiga déployée pour **Le Dev à Gilles**.

API REST Django exposée sur le port `8000`, avec un worker asynchrone Celery (`taiga-async`) pour les tâches en arrière-plan.

---

## Stack technique

- Python 3.11
- Django + Django REST Framework
- PostgreSQL 14
- Celery + RabbitMQ
- Docker / Docker Swarm
- GitLab CI/CD

---

## Prérequis

- Docker & Docker Compose
- Python 3.11
- PostgreSQL 14

---

## Variables d'environnement

Les secrets sont gérés via **Ansible Vault** et **AWS SSM Parameter Store**.

Les principales variables à configurer :

| Variable | Description |
|---|---|
| `POSTGRES_DB` | Nom de la base de données |
| `POSTGRES_USER` | Utilisateur PostgreSQL |
| `POSTGRES_PASSWORD` | Mot de passe PostgreSQL |
| `DJANGO_SETTINGS_MODULE` | Module de settings Django |
| `DJANGO_SECRET_KEY` | Clé secrète Django |
| `RABBITMQ_USER` | Utilisateur RabbitMQ |
| `RABBITMQ_PASS` | Mot de passe RabbitMQ |

---

## Lancer en local

```bash
# Installer les dépendances
pip install -r requirements.txt

# Lancer les tests
python -m pytest tests/ --ignore=tests/unit -q

# Lancer avec Docker
docker build -t taiga-back .
docker run -p 8000:8000 taiga-back
```

---

## Pipeline CI/CD

| Stage | Description |
|---|---|
| `test` | Tests d'intégration pytest + coverage |
| `lint` | Flake8 (allow_failure) |
| `sonar` | Analyse SonarCloud |
| `build` | Build image Docker taguée SHA + branche |
| `push` | Push vers GitLab Registry |
| `deploy:staging` | Déploiement automatique sur staging |
| `deploy:prod` | Déploiement manuel sur prod |
| `load-test` | Tests de charge Locust (5 users, 30s) |
| `healthcheck` | Vérification API `/api/v1/` |

### Tags d'images

- `taiga-back:<SHA>` — image immuable par commit
- `taiga-back:staging` — dernière image de la branche staging
- `taiga-back:latest` — dernière image toutes branches

---

## Architecture de déploiement

Le service tourne sur Docker Swarm en `eu-west-3` (Paris) avec :

- 2 replicas `taiga-back` derrière un ALB
- 1 replica `taiga-async` (Celery worker)
- Accès via bastion SSH + ProxyJump
- Secrets récupérés depuis AWS SSM Parameter Store

---

## URLs

| Environnement | URL |
|---|---|
| Staging | https://staging.ledevagilles.com/api/v1/ |
| Production | https://ledevagilles.com/api/v1/ |
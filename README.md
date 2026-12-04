# LEAD/ON

LEAD/ON is a bilingual, gamified onboarding prototype for new leaders. Django renders the application, PostgreSQL stores journeys and learner progress, and Django Admin provides editable content. “Ask Lea” searches locally indexed documents with a deterministic, offline assistant that cites its sources.

The repository contains synthetic demo content only. The previous React/Vite and Firebase prototype has been retired.

## Quick start

Prerequisites: Docker Engine and Docker Compose v2.

Run from `people/anastasia/`:

```bash
cp .env.example .env
docker compose build
docker compose run --rm web python manage.py migrate
docker compose run --rm web python manage.py seed_demo
docker compose up
```

Open [http://localhost:8000](http://localhost:8000) and sign in with:

- Username: `demo`
- Password: `demo-only-change-me`

These are fictional local credentials from `.env.example`. Change all placeholder secrets before any shared deployment.

For later starts, run `docker compose up`. Stop the application with `docker compose down`; database data remains in the `postgres_data` volume.

## What the prototype demonstrates

- English and Czech interfaces and seeded learning content
- Levels, missions, XP, journey unlocking, and learner interests
- Real-world reflection prompts when completing missions
- A leaderboard and completed-mission profiles
- Editable journeys, missions, and resources through Django Admin
- A searchable document library with protected source downloads
- “Ask Lea,” an offline extractive assistant with citations and preferred-name memory
- Incremental indexing for TXT, Markdown, HTML, PDF, DOCX, PPTX, XLSX, and CSV

The assistant is not an LLM. It uses prioritized conversation rules and lexical passage retrieval, abstains when it cannot find evidence, and does not provide OCR or media transcription.

## Admin

Create a separate administrator account:

```bash
docker compose run --rm web python manage.py createsuperuser
```

Then open [http://localhost:8000/admin/](http://localhost:8000/admin/).

## Document ingestion

Place source files in `data/raw/CZ/` or `data/raw/EN/`. Raw files and generated indexes are intentionally excluded from Git.

Run an incremental index:

```bash
make ingest
```

To rebuild every document:

```bash
docker compose run --rm web python manage.py ingest_documents --rebuild
```

The index is written to `data/processed/CZ/` and `data/processed/EN/`. Unsupported or unreadable files are reported without stopping the remaining ingest.

## Validation

```bash
docker compose config --quiet
docker compose run --rm web python manage.py makemigrations --check --dry-run
docker compose run --rm web python manage.py check
docker compose run --rm web python manage.py test journey
```

For deployment checks, use a production `.env` and run:

```bash
docker compose run --rm web python manage.py check --deploy
```

Production mode expects HTTPS and enables secure cookies, SSL redirection, and a one-year HSTS policy by default.

## Environment variables

Every required variable is documented in `.env.example`. Important groups are:

- Django secret, debug, allowed-host, and CSRF settings
- PostgreSQL database name, user, password, host, and port
- Host web port and container user/group IDs
- Fictional demo username and password used only by `seed_demo`

Never commit `.env`, credentials, source documents, generated indexes, or local databases.

## Project layout

- `config/` — Django settings and URL/WSGI configuration
- `src/journey/` — models, views, migrations, tests, static assets, and management commands
- `src/templates/` — Django page templates
- `pipelines/` — document parsing, context building, and deterministic chat logic
- `data/raw/` — ignored local source documents
- `data/processed/` — ignored generated search indexes
- `docs/` — supplied hackathon presentation

## Known limitations

- The prototype has no public registration or production identity provider.
- Indexed documents remain on local disk and require a durable shared storage design for multi-instance deployment.
- Audio, video, images, and scanned PDFs are not transcribed or OCR'd.
- The demo is designed for local Docker Compose use; production hosting is not included.

.PHONY: setup ingest run migrate seed test check

setup:
	test -f .env || cp .env.example .env
	docker compose build

ingest:
	docker compose run --rm --user "$$(id -u):$$(id -g)" web python manage.py ingest_documents

run:
	docker compose up

migrate:
	docker compose run --rm web python manage.py migrate

seed:
	docker compose run --rm web python manage.py seed_demo

test:
	docker compose run --rm web python manage.py test journey

check:
	docker compose run --rm web python manage.py check

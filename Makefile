.DEFAULT_GOAL := help

COMPOSE ?= docker compose
PYTHON ?= python3
POSTMAN_GENERATOR := tools/postman/generate.py

.PHONY: help test-api test-web migrate postman postman-check seed e2e

help:
	@printf '%s\n' \
	  'test-api  Run API unit tests in Compose' \
	  'test-web  Run web unit tests in Compose' \
	  'migrate   Upgrade the Compose database to the latest revision' \
	  'postman   Regenerate the Postman collection from OpenAPI' \
	  'postman-check  Check the generated collection for drift' \
	  'seed      Run the local sample-data seed command' \
	  'e2e       Run Playwright against the running Compose stack'

test-api:
	$(COMPOSE) exec -T api pytest -m unit

test-web:
	$(COMPOSE) exec -T web npm test -- --exclude 'e2e/**'

migrate:
	$(COMPOSE) exec -T api alembic upgrade head

postman:
	$(PYTHON) $(POSTMAN_GENERATOR)

postman-check:
	$(PYTHON) $(POSTMAN_GENERATOR) --check

seed:
	$(COMPOSE) exec -T api python -m app.tools.seed

e2e:
	$(COMPOSE) --profile e2e run --rm --no-deps -T playwright

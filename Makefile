SHELL := /usr/bin/env bash

.DEFAULT_GOAL := help

PROD_ENV_FILE ?= .env.prod
RELEASE_TAG ?=

.PHONY: help deploy-prod prod-status

help:
	@echo "Frekuence deployment commands"
	@echo
	@echo "  make deploy-prod                         Deploy the checked-out commit using .env.prod"
	@echo "  make deploy-prod PROD_ENV_FILE=/path     Use another protected production env file"
	@echo "  make deploy-prod RELEASE_TAG=<tag>       Override the default Git-SHA image tag"
	@echo "  make prod-status                         Show production service status"

deploy-prod:
	@FREKUENCE_PROD_ENV_FILE="$(PROD_ENV_FILE)" \
		FREKUENCE_RELEASE_TAG="$(RELEASE_TAG)" \
		./scripts/deploy-production.sh

prod-status:
	@docker compose --env-file "$(PROD_ENV_FILE)" ps

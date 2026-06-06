PROJECT := aws-devops-platform
COMPOSE := docker compose

.PHONY: up down logs ps api-shell terraform-plan terraform-apply

up:
	$(COMPOSE) up --build

down:
	$(COMPOSE) down

logs:
	$(COMPOSE) logs -f

ps:
	$(COMPOSE) ps

api-shell:
	$(COMPOSE) exec api bash

terraform-plan:
	cd infra/terraform/envs/dev && terraform init && terraform plan

terraform-apply:
	cd infra/terraform/envs/dev && terraform init && terraform apply


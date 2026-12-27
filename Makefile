# Base Angular Container
# Run `make` or `make help` to list available targets.

SHELL := /bin/bash
.DEFAULT_GOAL := help

APP_DIR        := src
DIST_DIR       := $(APP_DIR)/dist/angular-frontend/browser
IMAGE_DEV      := angular-frontend
IMAGE_PROD     := angular-frontend-prod
CONTAINER_DEV  := angular-frontend
CONTAINER_PROD := angular-frontend-prod
DEV_PORT       := 4200
PROD_PORT      := 8080
NODE_VERSION   := 22
REPO_NAME      := $(notdir $(CURDIR))
BASE_HREF      ?= /$(REPO_NAME)/

# Prefer Docker Compose V2, then fall back to docker-compose.
COMPOSE := $(shell docker compose version >/dev/null 2>&1 && echo "docker compose" || echo "docker-compose")

# Colors are enabled on a TTY unless NO_COLOR is set.
ifneq ($(NO_COLOR),)
  USE_COLOR :=
else ifeq ($(shell test -t 1 && echo yes),yes)
  USE_COLOR := 1
endif

ifdef USE_COLOR
  RESET   := \033[0m
  BOLD    := \033[1m
  DIM     := \033[2m
  RED     := \033[31m
  GREEN   := \033[32m
  YELLOW  := \033[33m
  BLUE    := \033[34m
  MAGENTA := \033[35m
  CYAN    := \033[36m
  WHITE   := \033[37m
else
  RESET   :=
  BOLD    :=
  DIM     :=
  RED     :=
  GREEN   :=
  YELLOW  :=
  BLUE    :=
  MAGENTA :=
  CYAN    :=
  WHITE   :=
endif

.PHONY: help install start build test test-ci lint clean \
	docker-build docker-up docker-down docker-logs docker-shell docker-restart \
	docker-prod-build docker-prod-up docker-prod-down docker-prod-logs \
	pages-build check

##@ Help

help: ## Show this help
	@printf "\n"
	@printf "  $(CYAN)$(BOLD)╭────────────────────────────────────────────────────────╮$(RESET)\n"
	@printf "  $(CYAN)$(BOLD)│$(RESET)  $(BOLD)$(WHITE)Base Angular Container$(RESET)                                $(CYAN)$(BOLD)│$(RESET)\n"
	@printf "  $(CYAN)$(BOLD)│$(RESET)  $(DIM)Angular · Docker · Make · GitHub Pages$(RESET)                $(CYAN)$(BOLD)│$(RESET)\n"
	@printf "  $(CYAN)$(BOLD)╰────────────────────────────────────────────────────────╯$(RESET)\n"
	@printf "\n"
	@printf "  $(BOLD)Usage$(RESET)\n"
	@printf "    $(GREEN)make$(RESET) $(CYAN)<target>$(RESET) $(DIM)[VAR=value]$(RESET)\n"
	@printf "\n"
	@awk 'BEGIN { \
		FS = ":.*##"; \
		section = ""; \
	} \
	/^##@/ { \
		section = substr($$0, 5); \
		printf "  $(BOLD)%s$(RESET)\n", section; \
		next; \
	} \
	/^[a-zA-Z0-9_.-]+:.*?##/ { \
		printf "    $(CYAN)%-20s$(RESET) %s\n", $$1, $$2; \
	} \
	END { printf "\n" }' $(MAKEFILE_LIST)
	@printf "  $(BOLD)Examples$(RESET)\n"
	@printf "    $(DIM)make install && make start$(RESET)\n"
	@printf "    $(DIM)make docker-up$(RESET)\n"
	@printf "    $(DIM)make pages-build BASE_HREF=/$(REPO_NAME)/$(RESET)\n"
	@printf "\n"
	@printf "  $(DIM)Dev server:$(RESET)  http://localhost:$(DEV_PORT)\n"
	@printf "  $(DIM)Prod image:$(RESET)  http://localhost:$(PROD_PORT)\n"
	@printf "\n"

##@ Application

install: ## Install Angular dependencies
	@printf "$(BLUE)→$(RESET) Installing dependencies in $(APP_DIR)/\n"
	cd $(APP_DIR) && npm ci

start: ## Start the Angular development server
	@printf "$(BLUE)→$(RESET) Starting dev server on http://localhost:$(DEV_PORT)\n"
	cd $(APP_DIR) && npm start

build: ## Create a production build
	@printf "$(BLUE)→$(RESET) Building production bundle\n"
	cd $(APP_DIR) && npm run build

test: ## Run unit tests in watch mode
	@printf "$(BLUE)→$(RESET) Running unit tests\n"
	cd $(APP_DIR) && npm test

test-ci: ## Run unit tests once (CI / headless)
	@printf "$(BLUE)→$(RESET) Running headless unit tests\n"
	cd $(APP_DIR) && npm run test:ci

lint: ## Type-check the Angular application
	@printf "$(BLUE)→$(RESET) Type-checking application sources\n"
	cd $(APP_DIR) && npx tsc -p tsconfig.app.json --noEmit

check: lint test-ci build ## Run type-check, tests, and production build

clean: ## Remove build artifacts, caches, and coverage
	@printf "$(YELLOW)→$(RESET) Cleaning generated files\n"
	rm -rf $(APP_DIR)/dist $(APP_DIR)/.angular $(APP_DIR)/coverage $(APP_DIR)/out-tsc

##@ Docker development

docker-build: ## Build the development Docker image
	@printf "$(BLUE)→$(RESET) Building development image $(IMAGE_DEV)\n"
	$(COMPOSE) build

docker-up: ## Start the development container
	@printf "$(BLUE)→$(RESET) Starting development container on http://localhost:$(DEV_PORT)\n"
	$(COMPOSE) up --build

docker-down: ## Stop and remove development containers
	@printf "$(YELLOW)→$(RESET) Stopping development containers\n"
	$(COMPOSE) down

docker-logs: ## Follow development container logs
	$(COMPOSE) logs -f

docker-shell: ## Open a shell in the development container
	$(COMPOSE) exec $(CONTAINER_DEV) sh

docker-restart: docker-down docker-up ## Restart the development container

##@ Docker production

docker-prod-build: ## Build the production nginx image
	@printf "$(BLUE)→$(RESET) Building production image $(IMAGE_PROD)\n"
	docker build -t $(IMAGE_PROD) .

docker-prod-up: docker-prod-build ## Run the production image
	@printf "$(BLUE)→$(RESET) Starting production container on http://localhost:$(PROD_PORT)\n"
	-docker rm -f $(CONTAINER_PROD) >/dev/null 2>&1
	docker run -d --name $(CONTAINER_PROD) -p $(PROD_PORT):80 $(IMAGE_PROD)
	@printf "$(GREEN)✓$(RESET) Production app: http://localhost:$(PROD_PORT)\n"

docker-prod-down: ## Stop and remove the production container
	@printf "$(YELLOW)→$(RESET) Stopping production container\n"
	-docker rm -f $(CONTAINER_PROD)

docker-prod-logs: ## Follow production container logs
	docker logs -f $(CONTAINER_PROD)

##@ GitHub Pages

pages-build: ## Build a static site for GitHub Pages
	@printf "$(BLUE)→$(RESET) Building GitHub Pages bundle with base href $(BASE_HREF)\n"
	cd $(APP_DIR) && npm run build -- --base-href $(BASE_HREF)
	cp $(DIST_DIR)/index.html $(DIST_DIR)/404.html
	touch $(DIST_DIR)/.nojekyll
	@printf "$(GREEN)✓$(RESET) Pages output: $(DIST_DIR)\n"

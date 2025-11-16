# BERT Deployment Makefile
# Provides convenient commands for deployment and management

.PHONY: help setup deploy deploy-prod deploy-staging start health-check rollback clean test

# Default target
.DEFAULT_GOAL := help

# Colors for output
BLUE := \033[0;34m
GREEN := \033[0;32m
YELLOW := \033[1;33m
NC := \033[0m # No Color

help: ## Show this help message
	@echo "$(BLUE)BERT Deployment Commands$(NC)"
	@echo ""
	@echo "$(GREEN)Available targets:$(NC)"
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "  $(YELLOW)%-20s$(NC) %s\n", $$1, $$2}'
	@echo ""
	@echo "$(GREEN)Examples:$(NC)"
	@echo "  make setup              # Initial setup"
	@echo "  make deploy             # Deploy to development"
	@echo "  make deploy-prod        # Deploy to production"
	@echo "  make health-check       # Run health checks"
	@echo ""

setup: ## Run initial setup (creates venv, installs dependencies)
	@echo "$(GREEN)Running setup...$(NC)"
	./setup.sh

setup-gpu: ## Run setup with GPU support
	@echo "$(GREEN)Running setup with GPU support...$(NC)"
	./setup.sh --gpu

deploy: ## Deploy to development environment
	@echo "$(GREEN)Deploying to development...$(NC)"
	./deploy.sh --env development

deploy-staging: ## Deploy to staging environment
	@echo "$(GREEN)Deploying to staging...$(NC)"
	./deploy.sh --env staging

deploy-prod: ## Deploy to production environment
	@echo "$(GREEN)Deploying to production...$(NC)"
	./deploy.sh --env production

deploy-quick: ## Quick deploy without tests
	@echo "$(GREEN)Quick deployment (skipping tests)...$(NC)"
	./deploy.sh --skip-tests

start-classifier: ## Start BERT classifier
	@echo "$(GREEN)Starting BERT classifier...$(NC)"
	./start.sh --mode classifier

start-squad: ## Start BERT SQuAD
	@echo "$(GREEN)Starting BERT SQuAD...$(NC)"
	./start.sh --mode squad

start-extract: ## Start BERT feature extraction
	@echo "$(GREEN)Starting BERT feature extraction...$(NC)"
	./start.sh --mode extract

start-pretraining: ## Start BERT pre-training
	@echo "$(GREEN)Starting BERT pre-training...$(NC)"
	./start.sh --mode pretraining

health-check: ## Run health checks
	@echo "$(GREEN)Running health checks...$(NC)"
	./health_check.sh

rollback: ## Show available backups for rollback
	@echo "$(GREEN)Available backups:$(NC)"
	./rollback.sh

test: ## Run all tests
	@echo "$(GREEN)Running tests...$(NC)"
	@if [ -d "venv" ]; then \
		. venv/bin/activate && \
		python3 tokenization_test.py && \
		python3 modeling_test.py && \
		python3 optimization_test.py && \
		echo "$(GREEN)All tests passed!$(NC)"; \
	else \
		echo "$(YELLOW)Virtual environment not found. Run 'make setup' first.$(NC)"; \
		exit 1; \
	fi

validate-config: ## Validate deployment configuration
	@echo "$(GREEN)Validating configuration...$(NC)"
	@if [ -d "venv" ]; then \
		. venv/bin/activate && python3 deploy_config.py; \
	else \
		echo "$(YELLOW)Virtual environment not found. Run 'make setup' first.$(NC)"; \
		exit 1; \
	fi

logs: ## Show recent deployment logs
	@echo "$(GREEN)Recent deployment logs:$(NC)"
	@if [ -f "logs/deploy.log" ]; then \
		tail -n 50 logs/deploy.log; \
	else \
		echo "$(YELLOW)No deployment logs found$(NC)"; \
	fi

logs-follow: ## Follow deployment logs in real-time
	@echo "$(GREEN)Following deployment logs (Ctrl+C to stop)...$(NC)"
	@if [ -f "logs/deploy.log" ]; then \
		tail -f logs/deploy.log; \
	else \
		echo "$(YELLOW)No deployment logs found$(NC)"; \
	fi

clean: ## Clean up generated files and caches
	@echo "$(GREEN)Cleaning up...$(NC)"
	find . -type d -name "__pycache__" -exec rm -rf {} + 2>/dev/null || true
	find . -type f -name "*.pyc" -delete 2>/dev/null || true
	find . -type f -name "*.pyo" -delete 2>/dev/null || true
	find . -type d -name "*.egg-info" -exec rm -rf {} + 2>/dev/null || true
	@echo "$(GREEN)Cleanup complete!$(NC)"

clean-all: ## Clean everything including venv and outputs (DESTRUCTIVE)
	@echo "$(YELLOW)WARNING: This will remove venv, output, and logs!$(NC)"
	@read -p "Are you sure? [y/N] " -n 1 -r; \
	echo; \
	if [[ $$REPLY =~ ^[Yy]$$ ]]; then \
		rm -rf venv output logs backups; \
		echo "$(GREEN)Full cleanup complete!$(NC)"; \
	else \
		echo "$(YELLOW)Cleanup cancelled$(NC)"; \
	fi

env-setup: ## Create .env file from template
	@if [ ! -f ".env" ]; then \
		cp .env.example .env; \
		echo "$(GREEN).env file created from template$(NC)"; \
		echo "$(YELLOW)Please edit .env to configure your deployment$(NC)"; \
	else \
		echo "$(YELLOW).env file already exists$(NC)"; \
	fi

download-model: ## Download BERT-Base uncased model
	@echo "$(GREEN)Downloading BERT-Base uncased model...$(NC)"
	@mkdir -p models
	@cd models && \
	if [ ! -d "uncased_L-12_H-768_A-12" ]; then \
		wget -q --show-progress https://storage.googleapis.com/bert_models/2018_10_18/uncased_L-12_H-768_A-12.zip && \
		unzip -q uncased_L-12_H-768_A-12.zip && \
		rm uncased_L-12_H-768_A-12.zip && \
		echo "$(GREEN)Model downloaded successfully!$(NC)"; \
	else \
		echo "$(YELLOW)Model already exists$(NC)"; \
	fi

download-model-large: ## Download BERT-Large uncased model
	@echo "$(GREEN)Downloading BERT-Large uncased model...$(NC)"
	@mkdir -p models
	@cd models && \
	if [ ! -d "uncased_L-24_H-1024_A-16" ]; then \
		wget -q --show-progress https://storage.googleapis.com/bert_models/2018_10_18/uncased_L-24_H-1024_A-16.zip && \
		unzip -q uncased_L-24_H-1024_A-16.zip && \
		rm uncased_L-24_H-1024_A-16.zip && \
		echo "$(GREEN)Model downloaded successfully!$(NC)"; \
	else \
		echo "$(YELLOW)Model already exists$(NC)"; \
	fi

status: ## Show deployment status
	@echo "$(BLUE)Deployment Status$(NC)"
	@echo ""
	@if [ -f ".deployment_timestamp" ]; then \
		echo "$(GREEN)Last Deployment:$(NC) $$(cat .deployment_timestamp)"; \
		echo "$(GREEN)Environment:$(NC) $$(cat .deployment_environment 2>/dev/null || echo 'unknown')"; \
	else \
		echo "$(YELLOW)No deployment found$(NC)"; \
	fi
	@echo ""
	@if [ -d "venv" ]; then \
		echo "$(GREEN)✓$(NC) Virtual environment exists"; \
	else \
		echo "$(YELLOW)✗$(NC) Virtual environment not found"; \
	fi
	@if [ -d "models" ] && [ "$$(ls -A models 2>/dev/null)" ]; then \
		echo "$(GREEN)✓$(NC) Models directory: $$(find models -maxdepth 1 -type d | wc -l) model(s)"; \
	else \
		echo "$(YELLOW)✗$(NC) No models found"; \
	fi
	@if [ -d "data" ]; then \
		echo "$(GREEN)✓$(NC) Data directory exists"; \
	else \
		echo "$(YELLOW)✗$(NC) Data directory not found"; \
	fi
	@if [ -d "output" ]; then \
		echo "$(GREEN)✓$(NC) Output directory exists"; \
	else \
		echo "$(YELLOW)✗$(NC) Output directory not found"; \
	fi
	@echo ""

info: ## Show system information
	@echo "$(BLUE)System Information$(NC)"
	@echo ""
	@echo "$(GREEN)OS:$(NC) $$(cat /etc/os-release 2>/dev/null | grep PRETTY_NAME | cut -d'=' -f2 | tr -d '\"' || echo 'Unknown')"
	@echo "$(GREEN)Python:$(NC) $$(python3 --version 2>/dev/null || echo 'Not installed')"
	@if [ -d "venv" ]; then \
		. venv/bin/activate && \
		echo "$(GREEN)TensorFlow:$(NC) $$(python3 -c 'import tensorflow as tf; print(tf.__version__)' 2>/dev/null || echo 'Not installed')"; \
	fi
	@echo "$(GREEN)Disk Space:$(NC) $$(df -h . | awk 'NR==2 {print $$4}') available"
	@echo "$(GREEN)Memory:$(NC) $$(free -h 2>/dev/null | awk 'NR==2 {print $$7}' || echo 'Unknown') available"
	@echo ""

all: setup env-setup deploy health-check ## Complete setup and deployment
	@echo "$(GREEN)Complete deployment finished!$(NC)"

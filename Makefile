.PHONY: help install dev-install test lint format clean docker-build docker-dev setup-auth

help:
	@echo "Available commands:"
	@echo "  install      Install production dependencies"
	@echo "  dev-install  Install development dependencies"
	@echo "  test         Run tests"
	@echo "  lint         Run linting"
	@echo "  format       Format code"
	@echo "  clean        Clean cache files"
	@echo "  docker-build Build Docker image"
	@echo "  docker-dev   Run development environment"
	@echo "  setup-auth   Setup Google authentication"

install:
	pip install -r requirements/prod.txt

dev-install:
	python -m venv venv
	./venv/bin/pip install --upgrade pip
	./venv/bin/pip install -r requirements/dev.txt

test:
	pytest tests/ -v --cov=src --cov-report=html

lint:
	flake8 src tests
	pylint src tests
	mypy src

format:
	black src tests
	isort src tests

clean:
	find . -type d -name __pycache__ -delete
	find . -type f -name "*.pyc" -delete
	rm -rf .pytest_cache
	rm -rf htmlcov
	rm -rf .coverage

docker-build:
	docker build -t google-suite-ai-assistant .

docker-dev:
	docker-compose -f docker-compose.dev.yml up --build

setup-auth:
	@echo "Please follow these steps to setup Google authentication:"
	@echo "1. Go to https://console.developers.google.com/"
	@echo "2. Create a new project or select existing one"
	@echo "3. Enable Gmail, Calendar, Drive, and Sheets APIs"
	@echo "4. Create OAuth 2.0 credentials"
	@echo "5. Download credentials and save as config/credentials.json"
	@echo "6. Copy .env.example to .env and update values"

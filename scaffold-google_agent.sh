#!/bin/bash

# Google Suite AI Assistant Project Setup Script
# This script creates the complete project structure and files

set -e  # Exit on any error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Project name
PROJECT_NAME="google-assistant"

echo -e "${BLUE}🚀 Setting up Google Suite AI Assistant Project${NC}"
echo -e "${YELLOW}Project: ${PROJECT_NAME}${NC}"
echo ""

# Create project directory
echo -e "${GREEN}📁 Creating project directory...${NC}"
# mkdir -p "$PROJECT_NAME"
# cd "$PROJECT_NAME"



# Create directory structure
echo -e "${GREEN}📂 Creating directory structure...${NC}"
mkdir -p .vscode
mkdir -p docker
mkdir -p src/{agents,services,utils,api,api/routes}
mkdir -p tests/{test_agents,test_services,test_utils}
mkdir -p config
mkdir -p requirements
mkdir -p scripts
mkdir -p logs

# Create VS Code configuration files
echo -e "${GREEN}⚙️ Creating VS Code configuration...${NC}"

cat > .vscode/settings.json << 'EOF'
{
    "python.defaultInterpreterPath": "./venv/bin/python",
    "python.linting.enabled": true,
    "python.linting.pylintEnabled": true,
    "python.linting.flake8Enabled": true,
    "python.formatting.provider": "black",
    "python.sortImports.args": ["--profile", "black"],
    "editor.formatOnSave": true,
    "editor.codeActionsOnSave": {
        "source.organizeImports": true
    },
    "files.exclude": {
        "**/__pycache__": true,
        "**/*.pyc": true,
        "**/venv": true,
        "**/.pytest_cache": true
    },
    "python.testing.pytestEnabled": true,
    "python.testing.pytestArgs": [
        "tests"
    ],
    "docker.defaultRegistryPath": "your-registry"
}
EOF

cat > .vscode/launch.json << 'EOF'
{
    "version": "0.2.0",
    "configurations": [
        {
            "name": "Python: FastAPI",
            "type": "python",
            "request": "launch",
            "program": "src/main.py",
            "console": "integratedTerminal",
            "cwd": "${workspaceFolder}",
            "env": {
                "PYTHONPATH": "${workspaceFolder}/src"
            }
        },
        {
            "name": "Python: Test",
            "type": "python",
            "request": "launch",
            "module": "pytest",
            "args": ["tests/"],
            "console": "integratedTerminal",
            "cwd": "${workspaceFolder}"
        },
        {
            "name": "Docker: Attach",
            "type": "python",
            "request": "attach",
            "connect": {
                "host": "localhost",
                "port": 5678
            }
        }
    ]
}
EOF

cat > .vscode/extensions.json << 'EOF'
{
    "recommendations": [
        "ms-python.python",
        "ms-python.flake8",
        "ms-python.black-formatter",
        "ms-python.isort",
        "ms-vscode.vscode-docker",
        "ms-vscode.makefile-tools",
        "redhat.vscode-yaml",
        "ms-python.pylint"
    ]
}
EOF

# Create Docker files
echo -e "${GREEN}🐳 Creating Docker configuration...${NC}"

cat > Dockerfile << 'EOF'
FROM python:3.11-slim

WORKDIR /app

# Install system dependencies
RUN apt-get update && apt-get install -y \
    gcc \
    g++ \
    && rm -rf /var/lib/apt/lists/*

# Copy requirements
COPY requirements/ requirements/
RUN pip install --no-cache-dir -r requirements/prod.txt

# Copy application code
COPY src/ src/
COPY config/ config/
COPY scripts/ scripts/

# Create non-root user
RUN useradd --create-home --shell /bin/bash appuser
RUN chown -R appuser:appuser /app
USER appuser

# Health check
HEALTHCHECK --interval=30s --timeout=30s --start-period=5s --retries=3 \
    CMD python -c "import requests; requests.get('http://localhost:8000/health')"

EXPOSE 8000

CMD ["python", "src/main.py"]
EOF

cat > docker/Dockerfile.dev << 'EOF'
FROM python:3.11-slim

WORKDIR /app

# Install system dependencies
RUN apt-get update && apt-get install -y \
    gcc \
    g++ \
    curl \
    && rm -rf /var/lib/apt/lists/*

# Copy requirements
COPY requirements/ requirements/
RUN pip install --no-cache-dir -r requirements/dev.txt

# Copy application code (will be overridden by volume in dev)
COPY . .

# Create non-root user
RUN useradd --create-home --shell /bin/bash appuser
RUN chown -R appuser:appuser /app
USER appuser

EXPOSE 8000 5678

CMD ["python", "src/main.py"]
EOF

cat > docker-compose.yml << 'EOF'
version: '3.8'

services:
  ai-assistant:
    build: .
    ports:
      - "8000:8000"
    environment:
      - ENVIRONMENT=production
      - LOG_LEVEL=INFO
    volumes:
      - ./config:/app/config:ro
      - ./logs:/app/logs
    restart: unless-stopped
    depends_on:
      - redis
    healthcheck:
      test: ["CMD", "curl", "-f", "http://localhost:8000/health"]
      interval: 30s
      timeout: 10s
      retries: 3

  redis:
    image: redis:7-alpine
    ports:
      - "6379:6379"
    volumes:
      - redis_data:/data
    restart: unless-stopped

volumes:
  redis_data:
EOF

cat > docker-compose.dev.yml << 'EOF'
version: '3.8'

services:
  ai-assistant-dev:
    build:
      context: .
      dockerfile: docker/Dockerfile.dev
    ports:
      - "8000:8000"
      - "5678:5678"  # Debug port
    environment:
      - ENVIRONMENT=development
      - LOG_LEVEL=DEBUG
      - PYTHONPATH=/app/src
    volumes:
      - .:/app
      - ./config:/app/config
    command: python -m debugpy --listen 0.0.0.0:5678 --wait-for-client src/main.py
    restart: "no"
    depends_on:
      - redis-dev

  redis-dev:
    image: redis:7-alpine
    ports:
      - "6379:6379"
EOF

# Create requirements files
echo -e "${GREEN}📦 Creating requirements files...${NC}"

cat > requirements/base.txt << 'EOF'
# Core framework
fastapi==0.104.1
uvicorn[standard]==0.24.0
pydantic==2.5.0
pydantic-settings==2.1.0

# Google API clients
google-auth==2.25.2
google-auth-oauthlib==1.2.0
google-auth-httplib2==0.2.0
google-api-python-client==2.108.0
google-cloud-storage==2.10.0

# AI/ML libraries
openai==1.3.9
langchain==0.0.350
langchain-openai==0.0.2
tiktoken==0.5.2

# Database and caching
redis==5.0.1
sqlalchemy==2.0.23
alembic==1.13.0

# Utilities
python-dotenv==1.0.0
httpx==0.25.2
aiofiles==23.2.1
python-multipart==0.0.6
jinja2==3.1.2
requests==2.31.0
EOF

cat > requirements/dev.txt << 'EOF'
-r base.txt

# Testing
pytest==7.4.3
pytest-asyncio==0.21.1
pytest-cov==4.1.0

# Development tools
black==23.11.0
isort==5.12.0
flake8==6.1.0
pylint==3.0.3
mypy==1.7.1
debugpy==1.8.0
pre-commit==3.6.0

# Documentation
mkdocs==1.5.3
mkdocs-material==9.4.8
EOF

cat > requirements/prod.txt << 'EOF'
-r base.txt

# Production extras
gunicorn==21.2.0
sentry-sdk[fastapi]==1.38.0
EOF

# Create main application file
echo -e "${GREEN}🐍 Creating main application...${NC}"

cat > src/main.py << 'EOF'
"""
Main application entry point for Google Suite AI Assistant
"""
import asyncio
import logging
from contextlib import asynccontextmanager

from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from api.routes import chat, webhooks
from utils.config import settings
from utils.logging_config import setup_logging


@asynccontextmanager
async def lifespan(app: FastAPI):
    """Application lifespan events"""
    # Startup
    setup_logging()
    logging.info("Starting Google Suite AI Assistant")
    
    yield
    
    # Shutdown
    logging.info("Shutting down Google Suite AI Assistant")


app = FastAPI(
    title="Google Suite AI Office Assistant",
    description="AI-powered assistant for Google Workspace automation",
    version="1.0.0",
    lifespan=lifespan
)

# CORS middleware
app.add_middleware(
    CORSMiddleware,
    allow_origins=settings.ALLOWED_ORIGINS,
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Routes
app.include_router(chat.router, prefix="/api/v1/chat", tags=["chat"])
app.include_router(webhooks.router, prefix="/api/v1/webhooks", tags=["webhooks"])


@app.get("/health")
async def health_check():
    """Health check endpoint"""
    return {"status": "healthy", "service": "google-suite-ai-assistant"}


if __name__ == "__main__":
    import uvicorn
    uvicorn.run(
        "main:app",
        host="0.0.0.0",
        port=8000,
        reload=settings.DEBUG,
        log_level="debug" if settings.DEBUG else "info"
    )
EOF

# Create configuration files
echo -e "${GREEN}⚙️ Creating configuration files...${NC}"

cat > src/utils/config.py << 'EOF'
"""
Configuration settings for the application
"""
import os
from typing import List

from pydantic_settings import BaseSettings


class Settings(BaseSettings):
    """Application settings"""
    
    # Environment
    ENVIRONMENT: str = "development"
    DEBUG: bool = True
    LOG_LEVEL: str = "DEBUG"
    
    # Google API
    GOOGLE_CREDENTIALS_FILE: str = "config/credentials.json"
    GOOGLE_TOKEN_FILE: str = "config/token.json"
    
    # OpenAI
    OPENAI_API_KEY: str = ""
    
    # Redis
    REDIS_URL: str = "redis://localhost:6379"
    
    # Security
    SECRET_KEY: str = "your-secret-key-change-in-production"
    ALLOWED_ORIGINS: List[str] = ["http://localhost:3000", "http://localhost:8080"]
    
    class Config:
        env_file = ".env"
        case_sensitive = True


settings = Settings()
EOF

cat > src/utils/logging_config.py << 'EOF'
"""
Logging configuration
"""
import logging
import logging.config
import os
from pathlib import Path

from utils.config import settings


def setup_logging():
    """Setup logging configuration"""
    
    # Create logs directory if it doesn't exist
    log_dir = Path("logs")
    log_dir.mkdir(exist_ok=True)
    
    logging_config = {
        "version": 1,
        "disable_existing_loggers": False,
        "formatters": {
            "default": {
                "format": "%(asctime)s - %(name)s - %(levelname)s - %(message)s",
                "datefmt": "%Y-%m-%d %H:%M:%S",
            },
            "detailed": {
                "format": "%(asctime)s - %(name)s - %(levelname)s - %(module)s - %(funcName)s - %(message)s",
                "datefmt": "%Y-%m-%d %H:%M:%S",
            },
        },
        "handlers": {
            "console": {
                "class": "logging.StreamHandler",
                "level": settings.LOG_LEVEL,
                "formatter": "default",
                "stream": "ext://sys.stdout",
            },
            "file": {
                "class": "logging.handlers.RotatingFileHandler",
                "level": "INFO",
                "formatter": "detailed",
                "filename": "logs/app.log",
                "maxBytes": 10485760,  # 10MB
                "backupCount": 5,
            },
        },
        "loggers": {
            "": {  # root logger
                "level": settings.LOG_LEVEL,
                "handlers": ["console", "file"],
                "propagate": False,
            },
        },
    }
    
    logging.config.dictConfig(logging_config)
EOF

# Create base agent classes
echo -e "${GREEN}🤖 Creating agent classes...${NC}"

cat > src/agents/base_agent.py << 'EOF'
"""
Base agent class for Google Suite AI Assistant
"""
from abc import ABC, abstractmethod
from typing import Any, Dict, List, Optional

from pydantic import BaseModel


class AgentResponse(BaseModel):
    """Standard response format for agents"""
    success: bool
    message: str
    data: Optional[Dict[str, Any]] = None
    error: Optional[str] = None


class BaseAgent(ABC):
    """Base class for all Google Suite agents"""
    
    def __init__(self, name: str, description: str):
        self.name = name
        self.description = description
        self.capabilities: List[str] = []
    
    @abstractmethod
    async def execute(self, task: str, context: Dict[str, Any]) -> AgentResponse:
        """Execute a task with given context"""
        pass
    
    @abstractmethod
    def get_capabilities(self) -> List[str]:
        """Return list of agent capabilities"""
        pass
    
    async def can_handle(self, task: str) -> bool:
        """Check if agent can handle the given task"""
        task_lower = task.lower()
        return any(capability in task_lower for capability in self.capabilities)
EOF

cat > src/agents/gmail_agent.py << 'EOF'
"""
Gmail agent for email management
"""
from typing import Any, Dict, List

from agents.base_agent import AgentResponse, BaseAgent
from services.google_gmail import GmailService


class GmailAgent(BaseAgent):
    """Agent for Gmail operations"""
    
    def __init__(self):
        super().__init__("Gmail Agent", "Handles email operations")
        self.gmail_service = GmailService()
        self.capabilities = [
            "email", "gmail", "send", "read", "compose",
            "inbox", "draft", "reply", "forward"
        ]
    
    async def execute(self, task: str, context: Dict[str, Any]) -> AgentResponse:
        """Execute Gmail-related tasks"""
        try:
            task_lower = task.lower()
            
            if "send" in task_lower or "compose" in task_lower:
                return await self._compose_email(task, context)
            elif "read" in task_lower or "inbox" in task_lower:
                return await self._read_emails(task, context)
            elif "reply" in task_lower:
                return await self._reply_email(task, context)
            else:
                return AgentResponse(
                    success=False,
                    message="Task not understood",
                    error="Unable to parse Gmail task"
                )
                
        except Exception as e:
            return AgentResponse(
                success=False,
                message="Error executing Gmail task",
                error=str(e)
            )
    
    async def _compose_email(self, task: str, context: Dict[str, Any]) -> AgentResponse:
        """Compose and send an email"""
        # TODO: Implement email composition
        return AgentResponse(
            success=True,
            message="Email composed successfully",
            data={"action": "compose_email"}
        )
    
    async def _read_emails(self, task: str, context: Dict[str, Any]) -> AgentResponse:
        """Read emails from inbox"""
        # TODO: Implement email reading
        return AgentResponse(
            success=True,
            message="Emails retrieved successfully",
            data={"action": "read_emails"}
        )
    
    async def _reply_email(self, task: str, context: Dict[str, Any]) -> AgentResponse:
        """Reply to an email"""
        # TODO: Implement email reply
        return AgentResponse(
            success=True,
            message="Reply sent successfully",
            data={"action": "reply_email"}
        )
    
    def get_capabilities(self) -> List[str]:
        """Return Gmail agent capabilities"""
        return self.capabilities
EOF

# Create service classes
echo -e "${GREEN}🔧 Creating service classes...${NC}"

cat > src/services/google_auth.py << 'EOF'
"""
Google OAuth2 authentication service
"""
import json
import os
from typing import Optional

from google.auth.transport.requests import Request
from google.oauth2.credentials import Credentials
from google_auth_oauthlib.flow import InstalledAppFlow
from googleapiclient.discovery import build

from utils.config import settings


class GoogleAuthService:
    """Service for handling Google OAuth2 authentication"""
    
    SCOPES = [
        'https://www.googleapis.com/auth/gmail.modify',
        'https://www.googleapis.com/auth/calendar',
        'https://www.googleapis.com/auth/drive',
        'https://www.googleapis.com/auth/spreadsheets'
    ]
    
    def __init__(self):
        self.creds: Optional[Credentials] = None
        self.credentials_file = settings.GOOGLE_CREDENTIALS_FILE
        self.token_file = settings.GOOGLE_TOKEN_FILE
    
    async def authenticate(self) -> Credentials:
        """Authenticate with Google APIs"""
        if os.path.exists(self.token_file):
            self.creds = Credentials.from_authorized_user_file(
                self.token_file, self.SCOPES
            )
        
        if not self.creds or not self.creds.valid:
            if self.creds and self.creds.expired and self.creds.refresh_token:
                self.creds.refresh(Request())
            else:
                flow = InstalledAppFlow.from_client_secrets_file(
                    self.credentials_file, self.SCOPES
                )
                self.creds = flow.run_local_server(port=0)
            
            # Save credentials for next run
            with open(self.token_file, 'w') as token:
                token.write(self.creds.to_json())
        
        return self.creds
    
    async def get_service(self, service_name: str, version: str):
        """Get authenticated Google API service"""
        if not self.creds:
            await self.authenticate()
        
        return build(service_name, version, credentials=self.creds)
EOF

cat > src/services/google_gmail.py << 'EOF'
"""
Gmail service for email operations
"""
from typing import Any, Dict, List, Optional

from services.google_auth import GoogleAuthService


class GmailService:
    """Service for Gmail operations"""
    
    def __init__(self):
        self.auth_service = GoogleAuthService()
        self.service = None
    
    async def _get_service(self):
        """Get Gmail service instance"""
        if not self.service:
            self.service = await self.auth_service.get_service('gmail', 'v1')
        return self.service
    
    async def get_messages(self, query: str = "", max_results: int = 10) -> List[Dict[str, Any]]:
        """Get messages from Gmail"""
        service = await self._get_service()
        
        try:
            results = service.users().messages().list(
                userId='me', q=query, maxResults=max_results
            ).execute()
            
            messages = results.get('messages', [])
            return messages
        
        except Exception as e:
            raise Exception(f"Failed to get messages: {str(e)}")
    
    async def send_message(self, to: str, subject: str, body: str) -> Dict[str, Any]:
        """Send an email message"""
        # TODO: Implement message sending
        pass
    
    async def reply_to_message(self, message_id: str, body: str) -> Dict[str, Any]:
        """Reply to a message"""
        # TODO: Implement message reply
        pass
EOF

# Create API routes
echo -e "${GREEN}🌐 Creating API routes...${NC}"

cat > src/api/routes/chat.py << 'EOF'
"""
Chat API routes
"""
from fastapi import APIRouter, HTTPException
from pydantic import BaseModel
from typing import Any, Dict

from agents.gmail_agent import GmailAgent

router = APIRouter()


class ChatRequest(BaseModel):
    message: str
    context: Dict[str, Any] = {}


class ChatResponse(BaseModel):
    response: str
    agent_used: str
    data: Dict[str, Any] = {}


@router.post("/", response_model=ChatResponse)
async def chat(request: ChatRequest):
    """Process chat message and route to appropriate agent"""
    
    # Simple routing logic - expand as needed
    gmail_agent = GmailAgent()
    
    if await gmail_agent.can_handle(request.message):
        result = await gmail_agent.execute(request.message, request.context)
        
        return ChatResponse(
            response=result.message,
            agent_used=gmail_agent.name,
            data=result.data or {}
        )
    
    # Default response if no agent can handle
    return ChatResponse(
        response="I'm not sure how to help with that yet. I can assist with Gmail operations.",
        agent_used="Default",
        data={}
    )
EOF

cat > src/api/routes/webhooks.py << 'EOF'
"""
Webhook API routes
"""
from fastapi import APIRouter, Request
from typing import Any, Dict

router = APIRouter()


@router.post("/google")
async def google_webhook(request: Request):
    """Handle Google API webhooks"""
    # TODO: Implement Google webhook handling
    return {"status": "received"}


@router.post("/gmail")
async def gmail_webhook(request: Request):
    """Handle Gmail-specific webhooks"""
    # TODO: Implement Gmail webhook handling
    return {"status": "received"}
EOF

# Create __init__ files
echo -e "${GREEN}📝 Creating __init__ files...${NC}"

touch src/__init__.py
touch src/agents/__init__.py
touch src/services/__init__.py
touch src/utils/__init__.py
touch src/api/__init__.py
touch src/api/routes/__init__.py
touch tests/__init__.py
touch tests/test_agents/__init__.py
touch tests/test_services/__init__.py
touch tests/test_utils/__init__.py

# Create environment and config files
echo -e "${GREEN}🔧 Creating environment files...${NC}"

cat > .env.example << 'EOF'
# Application
ENVIRONMENT=development
DEBUG=true
LOG_LEVEL=DEBUG

# Google API
GOOGLE_CREDENTIALS_FILE=config/credentials.json
GOOGLE_TOKEN_FILE=config/token.json

# OpenAI (for AI capabilities)
OPENAI_API_KEY=your_openai_api_key_here

# Redis
REDIS_URL=redis://localhost:6379

# Security
SECRET_KEY=your_secret_key_here
ALLOWED_ORIGINS=["http://localhost:3000", "http://localhost:8080"]
EOF

cat > config/credentials.json.example << 'EOF'
{
  "installed": {
    "client_id": "your_client_id_here",
    "project_id": "your_project_id_here",
    "auth_uri": "https://accounts.google.com/o/oauth2/auth",
    "token_uri": "https://oauth2.googleapis.com/token",
    "auth_provider_x509_cert_url": "https://www.googleapis.com/oauth2/v1/certs",
    "client_secret": "your_client_secret_here",
    "redirect_uris": ["http://localhost"]
  }
}
EOF

# Create Makefile
echo -e "${GREEN}🛠️ Creating Makefile...${NC}"

cat > Makefile << 'EOF'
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
EOF

# Create .gitignore
echo -e "${GREEN}🙈 Creating .gitignore...${NC}"

cat > .gitignore << 'EOF'
# Python
__pycache__/
*.py[cod]
*$py.class
*.so
.Python
build/
develop-eggs/
dist/
downloads/
eggs/
.eggs/
lib/
lib64/
parts/
sdist/
var/
wheels/
*.egg-info/
.installed.cfg
*.egg
MANIFEST

# Virtual environments
venv/
env/
ENV/

# Environment variables
.env
.env.local
.env.development.local
.env.test.local
.env.production.local

# IDE
.vscode/
.idea/
*.swp
*.swo
*~

# Google credentials
config/credentials.json
config/token.json

# Logs
logs/
*.log

# Testing
.coverage
htmlcov/
.pytest_cache/
.tox/

# Docker
.dockerignore

# OS
.DS_Store
Thumbs.db

# Temporary files
*.tmp
*.temp
EOF

# Create basic test files
echo -e "${GREEN}🧪 Creating test files...${NC}"

cat > tests/test_agents/test_gmail_agent.py << 'EOF'
"""
Tests for Gmail agent
"""
import pytest
from unittest.mock import AsyncMock

from agents.gmail_agent import GmailAgent


@pytest.mark.asyncio
async def test_gmail_agent_can_handle():
    """Test if Gmail agent can handle email tasks"""
    agent = GmailAgent()
    
    assert await agent.can_handle("send an email")
    assert await agent.can_handle("read my inbox")
    assert not await agent.can_handle("schedule a meeting")


@pytest.mark.asyncio
async def test_gmail_agent_execute():
    """Test Gmail agent execution"""
    agent = GmailAgent()
    
    result = await agent.execute("send an email", {})
    
    assert result.success is True
    assert "compose_email" in result.data["action"]
EOF

cat > pyproject.toml << 'EOF'
[build-system]
requires = ["setuptools>=61.0", "wheel"]
build-backend = "setuptools.build_meta"

[project]
name = "google-suite-ai-assistant"
version = "1.0.0"
description = "AI-powered assistant for Google Workspace automation"
authors = [
    {name = "Your Name", email = "your.email@example.com"},
]
license = {text = "MIT"}
readme = "README.md"
requires-python = ">=3.11"

[tool.black]
line-length = 88
target-version = ['py311']
include = '\.pyi?$'
extend-exclude = '''
/(
  # directories
  \.eggs
  | \.git
  | \.hg
  | \.mypy_cache
  | \.tox
  | \.venv
  | build
  | dist
)/
'''

[tool.isort]
profile = "black"
multi_line_output = 3
line_length = 88

[tool.pytest.ini_options]
minversion = "6.0"
addopts = "-ra -q --strict-markers"
testpaths = [
    "tests",
]
python_files = [
    "test_*.py",
    "*_test.py",
]
EOF

# Create README
echo -e "${GREEN}📖 Creating README...${NC}"

cat > README.md << 'EOF'
# Google Suite AI Office Assistant

An AI-powered office assistant that integrates with Google Workspace (Gmail, Calendar, Drive, Sheets) to automate common tasks and provide intelligent assistance.

## Features

- 🤖 **Multi-Agent Architecture**: Specialized agents for different Google services
- 📧 **Gmail Integration**: Read, compose, and manage emails
- 📅 **Calendar Management**: Schedule and manage meetings
- 📁 **Drive Operations**: File management and sharing
- 📊 **Sheets Automation**: Data manipulation and analysis
- 🔐 **Secure OAuth2**: Google API authentication
- 🐳 **Docker Ready**: Containerized development and deployment
- 🧪 **Test Coverage**: Comprehensive testing framework

## Quick Start

1. **Setup Project**:
   ```bash
   cp .env.example .env
   make dev-install
   ```

2. **Configure Google API**:
   - Copy `config/credentials.json.example` to `config/credentials.json`
   - Add your Google OAuth2 credentials
   - Run `make setup-auth` for detailed instructions

3. **Run Development Server**:
   ```bash
   # Local development
   source venv/bin/activate
   python src/main.py
   
   # Or with Docker
   make docker-dev
   ```

4. **Test API**:
   ```bash
   curl http://localhost:8000/health
   ```

## Development

- **Format Code**: `make format`
- **Run Tests**: `make test`
- **Lint Code**: `make lint`
- **Clean Cache**: `make clean`

## API Documentation

Visit `http://localhost:8000/docs` for interactive API documentation.

## License

MIT License - see LICENSE file for details.
EOF

# Create setup script
echo -e "${GREEN}🚀 Creating setup script...${NC}"

cat > scripts/setup.sh << 'EOF'
#!/bin/bash

echo "🚀 Setting up Google Suite AI Assistant development environment..."

# Create virtual environment
python -m venv venv
source venv/bin/activate

# Upgrade pip
pip install --upgrade pip

# Install dependencies
pip install -r requirements/dev.txt

echo "✅ Setup complete!"
echo ""
echo "Next steps:"
echo "1. Copy .env.example to .env and configure"
echo "2. Setup Google API credentials in config/credentials.json"
echo "3. Run: source venv/bin/activate"
echo "4. Run: python src/main.py"
EOF

chmod +x scripts/setup.sh

# Final setup
echo -e "${GREEN}🎯 Final setup...${NC}"
cp .env.example .env

echo ""
echo -e "${GREEN}✅ Setup complete!${NC}"
echo ""
echo -e "${YELLOW}🚀 Next steps:${NC}"
echo "1. Copy config/credentials.json.example to config/credentials.json"
echo "2. Add your Google OAuth2 credentials to config/credentials.json"
echo "3. Update .env file with your API keys"
echo "4. Run: make dev-install"
echo "5. Run: source venv/bin/activate"
echo "6. Run: python src/main.py"
echo ""
echo -e "${BLUE}📚 Documentation:${NC}"
echo "- API docs: http://localhost:8000/docs"
echo "- Health check: http://localhost:8000/health"
echo ""
echo -e "${BLUE}📋 Available commands:${NC}"
echo "- make help          # Show all available commands"
echo "- make dev-install   # Setup development environment" 
echo "- make docker-dev    # Run with Docker"
echo "- make test          # Run tests"
echo "- make format        # Format code"
echo ""
echo -e "${GREEN}🎉 Ready to code!${NC}"
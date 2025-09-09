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

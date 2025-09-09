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

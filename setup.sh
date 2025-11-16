#!/bin/bash

###############################################################################
# BERT Project Setup Script
# Description: Sets up the environment and installs dependencies
# Usage: ./setup.sh [--gpu]
###############################################################################

set -e  # Exit on error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Logging functions
log_info() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

log_warn() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Parse arguments
USE_GPU=false
while [[ $# -gt 0 ]]; do
    case $1 in
        --gpu)
            USE_GPU=true
            shift
            ;;
        *)
            log_error "Unknown option: $1"
            exit 1
            ;;
    esac
done

log_info "Starting BERT project setup..."

# Check if running on Amazon Linux
if [ -f /etc/os-release ]; then
    . /etc/os-release
    log_info "Detected OS: $NAME $VERSION"
fi

# Check Python version
log_info "Checking Python installation..."
if ! command -v python3 &> /dev/null; then
    log_error "Python 3 is not installed. Please install Python 3 first."
    exit 1
fi

PYTHON_VERSION=$(python3 --version | cut -d' ' -f2)
log_info "Python version: $PYTHON_VERSION"

# Check pip installation
log_info "Checking pip installation..."
if ! command -v pip3 &> /dev/null; then
    log_warn "pip3 not found. Installing pip..."
    python3 -m ensurepip --upgrade || {
        log_error "Failed to install pip"
        exit 1
    }
fi

# Upgrade pip
log_info "Upgrading pip..."
python3 -m pip install --upgrade pip

# Create virtual environment
log_info "Creating virtual environment..."
if [ ! -d "venv" ]; then
    python3 -m venv venv
    log_info "Virtual environment created successfully"
else
    log_warn "Virtual environment already exists"
fi

# Activate virtual environment
log_info "Activating virtual environment..."
source venv/bin/activate

# Install dependencies
log_info "Installing Python dependencies..."
if [ -f "requirements.txt" ]; then
    if [ "$USE_GPU" = true ]; then
        log_info "Installing TensorFlow GPU version..."
        pip install tensorflow-gpu>=1.11.0
    else
        log_info "Installing TensorFlow CPU version..."
        pip install tensorflow>=1.11.0
    fi
    
    # Install other dependencies if any
    log_info "Installing additional dependencies..."
    pip install -r requirements.txt
else
    log_error "requirements.txt not found"
    exit 1
fi

# Create necessary directories
log_info "Creating necessary directories..."
mkdir -p logs
mkdir -p models
mkdir -p data
mkdir -p output

# Set permissions
chmod +x deploy.sh 2>/dev/null || true
chmod +x start.sh 2>/dev/null || true
chmod +x health_check.sh 2>/dev/null || true
chmod +x rollback.sh 2>/dev/null || true

log_info "Setup completed successfully!"
log_info "To activate the virtual environment, run: source venv/bin/activate"

# Display next steps
echo ""
log_info "Next steps:"
echo "  1. Configure environment variables in .env file"
echo "  2. Download pre-trained BERT models if needed"
echo "  3. Run ./deploy.sh to deploy the application"

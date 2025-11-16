#!/bin/bash

###############################################################################
# BERT Project Deployment Script
# Description: Deploys the BERT application with configuration
# Usage: ./deploy.sh [--env production|staging|development]
###############################################################################

set -e  # Exit on error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Logging functions
log_info() {
    echo -e "${GREEN}[INFO]${NC} $1"
    echo "[$(date +'%Y-%m-%d %H:%M:%S')] [INFO] $1" >> logs/deploy.log
}

log_warn() {
    echo -e "${YELLOW}[WARN]${NC} $1"
    echo "[$(date +'%Y-%m-%d %H:%M:%S')] [WARN] $1" >> logs/deploy.log
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
    echo "[$(date +'%Y-%m-%d %H:%M:%S')] [ERROR] $1" >> logs/deploy.log
}

log_success() {
    echo -e "${BLUE}[SUCCESS]${NC} $1"
    echo "[$(date +'%Y-%m-%d %H:%M:%S')] [SUCCESS] $1" >> logs/deploy.log
}

# Default values
ENVIRONMENT="development"
SKIP_TESTS=false
BACKUP_ENABLED=true

# Parse arguments
while [[ $# -gt 0 ]]; do
    case $1 in
        --env)
            ENVIRONMENT="$2"
            shift 2
            ;;
        --skip-tests)
            SKIP_TESTS=true
            shift
            ;;
        --no-backup)
            BACKUP_ENABLED=false
            shift
            ;;
        *)
            log_error "Unknown option: $1"
            exit 1
            ;;
    esac
done

# Create logs directory if it doesn't exist
mkdir -p logs

log_info "=========================================="
log_info "BERT Deployment Script"
log_info "Environment: $ENVIRONMENT"
log_info "=========================================="

# Check if virtual environment exists
if [ ! -d "venv" ]; then
    log_error "Virtual environment not found. Please run ./setup.sh first."
    exit 1
fi

# Activate virtual environment
log_info "Activating virtual environment..."
source venv/bin/activate

# Load environment variables
if [ -f ".env" ]; then
    log_info "Loading environment variables from .env file..."
    export $(cat .env | grep -v '^#' | xargs)
else
    log_warn ".env file not found. Using default configuration."
fi

# Backup current deployment (if enabled)
if [ "$BACKUP_ENABLED" = true ]; then
    log_info "Creating backup of current deployment..."
    BACKUP_DIR="backups/backup_$(date +'%Y%m%d_%H%M%S')"
    mkdir -p "$BACKUP_DIR"
    
    # Backup models and output directories
    if [ -d "models" ]; then
        cp -r models "$BACKUP_DIR/" 2>/dev/null || true
    fi
    if [ -d "output" ]; then
        cp -r output "$BACKUP_DIR/" 2>/dev/null || true
    fi
    
    log_info "Backup created at: $BACKUP_DIR"
fi

# Verify Python dependencies
log_info "Verifying Python dependencies..."
python3 -c "import tensorflow as tf; print('TensorFlow version:', tf.__version__)" || {
    log_error "TensorFlow is not properly installed"
    exit 1
}

# Run tests (if not skipped)
if [ "$SKIP_TESTS" = false ]; then
    log_info "Running tests..."
    
    # Run tokenization tests
    if [ -f "tokenization_test.py" ]; then
        log_info "Running tokenization tests..."
        python3 tokenization_test.py || {
            log_error "Tokenization tests failed"
            exit 1
        }
    fi
    
    # Run modeling tests
    if [ -f "modeling_test.py" ]; then
        log_info "Running modeling tests..."
        python3 modeling_test.py || {
            log_error "Modeling tests failed"
            exit 1
        }
    fi
    
    # Run optimization tests
    if [ -f "optimization_test.py" ]; then
        log_info "Running optimization tests..."
        python3 optimization_test.py || {
            log_error "Optimization tests failed"
            exit 1
        }
    fi
    
    log_success "All tests passed!"
else
    log_warn "Skipping tests as requested"
fi

# Download pre-trained models (if configured)
if [ ! -z "$BERT_MODEL_URL" ]; then
    log_info "Downloading pre-trained BERT model..."
    MODEL_DIR="models/$(basename $BERT_MODEL_URL .zip)"
    
    if [ ! -d "$MODEL_DIR" ]; then
        mkdir -p models
        cd models
        wget -q --show-progress "$BERT_MODEL_URL" -O model.zip || {
            log_error "Failed to download model"
            cd ..
            exit 1
        }
        unzip -q model.zip
        rm model.zip
        cd ..
        log_success "Model downloaded and extracted successfully"
    else
        log_info "Model already exists at: $MODEL_DIR"
    fi
fi

# Create necessary directories
log_info "Creating necessary directories..."
mkdir -p logs
mkdir -p models
mkdir -p data
mkdir -p output

# Set environment-specific configurations
case $ENVIRONMENT in
    production)
        log_info "Configuring for production environment..."
        export TF_CPP_MIN_LOG_LEVEL=2
        ;;
    staging)
        log_info "Configuring for staging environment..."
        export TF_CPP_MIN_LOG_LEVEL=1
        ;;
    development)
        log_info "Configuring for development environment..."
        export TF_CPP_MIN_LOG_LEVEL=0
        ;;
    *)
        log_error "Unknown environment: $ENVIRONMENT"
        exit 1
        ;;
esac

# Validate deployment
log_info "Validating deployment..."
python3 -c "
import sys
import os

# Check if required files exist
required_files = ['modeling.py', 'tokenization.py', 'optimization.py']
missing_files = [f for f in required_files if not os.path.exists(f)]

if missing_files:
    print(f'Missing required files: {missing_files}')
    sys.exit(1)

print('Deployment validation successful')
" || {
    log_error "Deployment validation failed"
    exit 1
}

# Create deployment marker
echo "$(date +'%Y-%m-%d %H:%M:%S')" > .deployment_timestamp
echo "$ENVIRONMENT" > .deployment_environment

log_success "=========================================="
log_success "Deployment completed successfully!"
log_success "Environment: $ENVIRONMENT"
log_success "Timestamp: $(date +'%Y-%m-%d %H:%M:%S')"
log_success "=========================================="

# Display next steps
echo ""
log_info "Next steps:"
echo "  1. Run ./start.sh to start the application"
echo "  2. Monitor logs in the logs/ directory"
echo "  3. Run ./health_check.sh to verify the deployment"

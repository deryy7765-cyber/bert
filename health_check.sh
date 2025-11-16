#!/bin/bash

###############################################################################
# BERT Health Check Script
# Description: Performs health checks on the BERT deployment
# Usage: ./health_check.sh
###############################################################################

set -e  # Exit on error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Counters
PASSED=0
FAILED=0
WARNINGS=0

# Logging functions
log_info() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

log_warn() {
    echo -e "${YELLOW}[WARN]${NC} $1"
    ((WARNINGS++))
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
    ((FAILED++))
}

log_success() {
    echo -e "${BLUE}[PASS]${NC} $1"
    ((PASSED++))
}

log_info "=========================================="
log_info "BERT Health Check"
log_info "Timestamp: $(date +'%Y-%m-%d %H:%M:%S')"
log_info "=========================================="
echo ""

# Check 1: Virtual environment
log_info "Checking virtual environment..."
if [ -d "venv" ]; then
    log_success "Virtual environment exists"
else
    log_error "Virtual environment not found"
fi

# Check 2: Python installation
log_info "Checking Python installation..."
if command -v python3 &> /dev/null; then
    PYTHON_VERSION=$(python3 --version)
    log_success "Python is installed: $PYTHON_VERSION"
else
    log_error "Python 3 is not installed"
fi

# Check 3: Activate virtual environment and check dependencies
if [ -d "venv" ]; then
    source venv/bin/activate
    
    # Check TensorFlow
    log_info "Checking TensorFlow installation..."
    if python3 -c "import tensorflow" 2>/dev/null; then
        TF_VERSION=$(python3 -c "import tensorflow as tf; print(tf.__version__)")
        log_success "TensorFlow is installed: $TF_VERSION"
    else
        log_error "TensorFlow is not installed or not working"
    fi
    
    # Check required Python modules
    log_info "Checking required Python modules..."
    REQUIRED_MODULES=("modeling" "tokenization" "optimization")
    
    for module in "${REQUIRED_MODULES[@]}"; do
        if [ -f "${module}.py" ]; then
            if python3 -c "import ${module}" 2>/dev/null; then
                log_success "Module ${module} is available and importable"
            else
                log_error "Module ${module} exists but has import errors"
            fi
        else
            log_error "Module ${module}.py not found"
        fi
    done
fi

# Check 4: Required files
log_info "Checking required files..."
REQUIRED_FILES=(
    "modeling.py"
    "tokenization.py"
    "optimization.py"
    "run_classifier.py"
    "run_squad.py"
    "extract_features.py"
    "create_pretraining_data.py"
    "run_pretraining.py"
)

for file in "${REQUIRED_FILES[@]}"; do
    if [ -f "$file" ]; then
        log_success "File $file exists"
    else
        log_error "File $file not found"
    fi
done

# Check 5: Directory structure
log_info "Checking directory structure..."
REQUIRED_DIRS=("logs" "models" "data" "output")

for dir in "${REQUIRED_DIRS[@]}"; do
    if [ -d "$dir" ]; then
        log_success "Directory $dir exists"
    else
        log_warn "Directory $dir not found (will be created on deployment)"
    fi
done

# Check 6: Deployment status
log_info "Checking deployment status..."
if [ -f ".deployment_timestamp" ]; then
    DEPLOY_TIME=$(cat .deployment_timestamp)
    DEPLOY_ENV=$(cat .deployment_environment 2>/dev/null || echo "unknown")
    log_success "Last deployment: $DEPLOY_TIME (Environment: $DEPLOY_ENV)"
else
    log_warn "No deployment timestamp found"
fi

# Check 7: Model availability
log_info "Checking model availability..."
if [ -d "models" ]; then
    MODEL_COUNT=$(find models -maxdepth 1 -type d | wc -l)
    if [ $MODEL_COUNT -gt 1 ]; then
        log_success "Found $((MODEL_COUNT - 1)) model(s) in models directory"
        find models -maxdepth 1 -type d | tail -n +2 | while read model; do
            echo "  - $(basename $model)"
        done
    else
        log_warn "No models found in models directory"
    fi
else
    log_warn "Models directory not found"
fi

# Check 8: Disk space
log_info "Checking disk space..."
DISK_USAGE=$(df -h . | awk 'NR==2 {print $5}' | sed 's/%//')
if [ $DISK_USAGE -lt 80 ]; then
    log_success "Disk usage: ${DISK_USAGE}%"
elif [ $DISK_USAGE -lt 90 ]; then
    log_warn "Disk usage: ${DISK_USAGE}% (approaching limit)"
else
    log_error "Disk usage: ${DISK_USAGE}% (critical)"
fi

# Check 9: Memory availability
log_info "Checking memory availability..."
if command -v free &> /dev/null; then
    MEMORY_USAGE=$(free | awk 'NR==2 {printf "%.0f", $3/$2 * 100}')
    if [ $MEMORY_USAGE -lt 80 ]; then
        log_success "Memory usage: ${MEMORY_USAGE}%"
    elif [ $MEMORY_USAGE -lt 90 ]; then
        log_warn "Memory usage: ${MEMORY_USAGE}% (high)"
    else
        log_error "Memory usage: ${MEMORY_USAGE}% (critical)"
    fi
else
    log_warn "Cannot check memory usage (free command not available)"
fi

# Check 10: Log files
log_info "Checking log files..."
if [ -d "logs" ]; then
    LOG_COUNT=$(find logs -type f -name "*.log" 2>/dev/null | wc -l)
    if [ $LOG_COUNT -gt 0 ]; then
        log_success "Found $LOG_COUNT log file(s)"
        
        # Check for recent errors in logs
        if find logs -type f -name "*.log" -mtime -1 -exec grep -l "ERROR" {} \; 2>/dev/null | grep -q .; then
            log_warn "Recent errors found in log files"
        fi
    else
        log_warn "No log files found"
    fi
fi

# Summary
echo ""
log_info "=========================================="
log_info "Health Check Summary"
log_info "=========================================="
echo -e "${BLUE}Passed:${NC} $PASSED"
echo -e "${YELLOW}Warnings:${NC} $WARNINGS"
echo -e "${RED}Failed:${NC} $FAILED"
echo ""

if [ $FAILED -eq 0 ]; then
    if [ $WARNINGS -eq 0 ]; then
        log_success "All health checks passed!"
        exit 0
    else
        log_warn "Health checks passed with warnings"
        exit 0
    fi
else
    log_error "Some health checks failed"
    exit 1
fi

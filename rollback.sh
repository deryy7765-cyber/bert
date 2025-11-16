#!/bin/bash

###############################################################################
# BERT Rollback Script
# Description: Rolls back to a previous deployment
# Usage: ./rollback.sh [backup_directory]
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
}

log_warn() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

log_success() {
    echo -e "${BLUE}[SUCCESS]${NC} $1"
}

log_info "=========================================="
log_info "BERT Rollback Script"
log_info "=========================================="

# Check if backups directory exists
if [ ! -d "backups" ]; then
    log_error "Backups directory not found"
    exit 1
fi

# If no backup directory specified, list available backups
if [ -z "$1" ]; then
    log_info "Available backups:"
    echo ""
    
    BACKUP_COUNT=0
    for backup in backups/backup_*; do
        if [ -d "$backup" ]; then
            BACKUP_COUNT=$((BACKUP_COUNT + 1))
            BACKUP_NAME=$(basename "$backup")
            BACKUP_DATE=$(echo "$BACKUP_NAME" | sed 's/backup_//' | sed 's/_/ /')
            echo "  $BACKUP_COUNT. $BACKUP_NAME (Created: $BACKUP_DATE)"
        fi
    done
    
    if [ $BACKUP_COUNT -eq 0 ]; then
        log_error "No backups found"
        exit 1
    fi
    
    echo ""
    log_info "Usage: ./rollback.sh <backup_directory>"
    log_info "Example: ./rollback.sh backups/backup_20231116_120000"
    exit 0
fi

BACKUP_DIR="$1"

# Validate backup directory
if [ ! -d "$BACKUP_DIR" ]; then
    log_error "Backup directory not found: $BACKUP_DIR"
    exit 1
fi

log_info "Rolling back to: $BACKUP_DIR"

# Create a backup of current state before rollback
log_info "Creating backup of current state..."
CURRENT_BACKUP="backups/pre_rollback_$(date +'%Y%m%d_%H%M%S')"
mkdir -p "$CURRENT_BACKUP"

if [ -d "models" ]; then
    cp -r models "$CURRENT_BACKUP/" 2>/dev/null || true
fi
if [ -d "output" ]; then
    cp -r output "$CURRENT_BACKUP/" 2>/dev/null || true
fi

log_info "Current state backed up to: $CURRENT_BACKUP"

# Perform rollback
log_info "Restoring from backup..."

# Restore models
if [ -d "$BACKUP_DIR/models" ]; then
    log_info "Restoring models..."
    rm -rf models
    cp -r "$BACKUP_DIR/models" .
    log_success "Models restored"
else
    log_warn "No models found in backup"
fi

# Restore output
if [ -d "$BACKUP_DIR/output" ]; then
    log_info "Restoring output..."
    rm -rf output
    cp -r "$BACKUP_DIR/output" .
    log_success "Output restored"
else
    log_warn "No output found in backup"
fi

# Update deployment marker
echo "$(date +'%Y-%m-%d %H:%M:%S')" > .rollback_timestamp
echo "Rolled back from: $BACKUP_DIR" >> .rollback_timestamp

log_success "=========================================="
log_success "Rollback completed successfully!"
log_success "Restored from: $BACKUP_DIR"
log_success "Current state backed up to: $CURRENT_BACKUP"
log_success "=========================================="

echo ""
log_info "Next steps:"
echo "  1. Run ./health_check.sh to verify the rollback"
echo "  2. Test the application to ensure it's working correctly"
echo "  3. If issues persist, you can rollback again using: ./rollback.sh $CURRENT_BACKUP"

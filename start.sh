#!/bin/bash

###############################################################################
# BERT Application Start Script
# Description: Starts the BERT application services
# Usage: ./start.sh [--mode classifier|squad|pretraining|extract]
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

# Default values
MODE="classifier"
TASK_NAME="MRPC"
DATA_DIR="data"
OUTPUT_DIR="output"
MODEL_DIR="models"

# Parse arguments
while [[ $# -gt 0 ]]; do
    case $1 in
        --mode)
            MODE="$2"
            shift 2
            ;;
        --task)
            TASK_NAME="$2"
            shift 2
            ;;
        --data-dir)
            DATA_DIR="$2"
            shift 2
            ;;
        --output-dir)
            OUTPUT_DIR="$2"
            shift 2
            ;;
        --model-dir)
            MODEL_DIR="$2"
            shift 2
            ;;
        *)
            log_error "Unknown option: $1"
            exit 1
            ;;
    esac
done

log_info "=========================================="
log_info "Starting BERT Application"
log_info "Mode: $MODE"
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
    log_info "Loading environment variables..."
    export $(cat .env | grep -v '^#' | xargs)
fi

# Create necessary directories
mkdir -p logs
mkdir -p "$OUTPUT_DIR"

# Start application based on mode
case $MODE in
    classifier)
        log_info "Starting BERT Classifier..."
        
        # Check if model directory exists
        if [ ! -d "$MODEL_DIR" ]; then
            log_error "Model directory not found: $MODEL_DIR"
            log_error "Please download a pre-trained model first"
            exit 1
        fi
        
        # Find the first model directory
        BERT_MODEL=$(find "$MODEL_DIR" -maxdepth 1 -type d | tail -n 1)
        
        if [ -z "$BERT_MODEL" ] || [ "$BERT_MODEL" = "$MODEL_DIR" ]; then
            log_error "No BERT model found in $MODEL_DIR"
            exit 1
        fi
        
        log_info "Using model: $BERT_MODEL"
        log_info "Task: $TASK_NAME"
        
        # Example classifier command (modify as needed)
        log_info "To run the classifier, use:"
        echo ""
        echo "python3 run_classifier.py \\"
        echo "  --task_name=$TASK_NAME \\"
        echo "  --do_train=true \\"
        echo "  --do_eval=true \\"
        echo "  --data_dir=$DATA_DIR/$TASK_NAME \\"
        echo "  --vocab_file=$BERT_MODEL/vocab.txt \\"
        echo "  --bert_config_file=$BERT_MODEL/bert_config.json \\"
        echo "  --init_checkpoint=$BERT_MODEL/bert_model.ckpt \\"
        echo "  --max_seq_length=128 \\"
        echo "  --train_batch_size=32 \\"
        echo "  --learning_rate=2e-5 \\"
        echo "  --num_train_epochs=3.0 \\"
        echo "  --output_dir=$OUTPUT_DIR/classifier_output/"
        ;;
        
    squad)
        log_info "Starting BERT SQuAD..."
        
        BERT_MODEL=$(find "$MODEL_DIR" -maxdepth 1 -type d | tail -n 1)
        
        if [ -z "$BERT_MODEL" ] || [ "$BERT_MODEL" = "$MODEL_DIR" ]; then
            log_error "No BERT model found in $MODEL_DIR"
            exit 1
        fi
        
        log_info "Using model: $BERT_MODEL"
        
        log_info "To run SQuAD, use:"
        echo ""
        echo "python3 run_squad.py \\"
        echo "  --vocab_file=$BERT_MODEL/vocab.txt \\"
        echo "  --bert_config_file=$BERT_MODEL/bert_config.json \\"
        echo "  --init_checkpoint=$BERT_MODEL/bert_model.ckpt \\"
        echo "  --do_train=True \\"
        echo "  --train_file=$DATA_DIR/train-v1.1.json \\"
        echo "  --do_predict=True \\"
        echo "  --predict_file=$DATA_DIR/dev-v1.1.json \\"
        echo "  --train_batch_size=12 \\"
        echo "  --learning_rate=3e-5 \\"
        echo "  --num_train_epochs=2.0 \\"
        echo "  --max_seq_length=384 \\"
        echo "  --doc_stride=128 \\"
        echo "  --output_dir=$OUTPUT_DIR/squad_output/"
        ;;
        
    pretraining)
        log_info "Starting BERT Pre-training..."
        
        BERT_MODEL=$(find "$MODEL_DIR" -maxdepth 1 -type d | tail -n 1)
        
        log_info "To run pre-training, first create training data:"
        echo ""
        echo "python3 create_pretraining_data.py \\"
        echo "  --input_file=$DATA_DIR/sample_text.txt \\"
        echo "  --output_file=$OUTPUT_DIR/tf_examples.tfrecord \\"
        echo "  --vocab_file=$BERT_MODEL/vocab.txt \\"
        echo "  --do_lower_case=True \\"
        echo "  --max_seq_length=128 \\"
        echo "  --max_predictions_per_seq=20 \\"
        echo "  --masked_lm_prob=0.15 \\"
        echo "  --random_seed=12345 \\"
        echo "  --dupe_factor=5"
        echo ""
        echo "Then run pre-training:"
        echo ""
        echo "python3 run_pretraining.py \\"
        echo "  --input_file=$OUTPUT_DIR/tf_examples.tfrecord \\"
        echo "  --output_dir=$OUTPUT_DIR/pretraining_output \\"
        echo "  --do_train=True \\"
        echo "  --do_eval=True \\"
        echo "  --bert_config_file=$BERT_MODEL/bert_config.json \\"
        echo "  --init_checkpoint=$BERT_MODEL/bert_model.ckpt \\"
        echo "  --train_batch_size=32 \\"
        echo "  --max_seq_length=128 \\"
        echo "  --max_predictions_per_seq=20 \\"
        echo "  --num_train_steps=20 \\"
        echo "  --num_warmup_steps=10 \\"
        echo "  --learning_rate=2e-5"
        ;;
        
    extract)
        log_info "Starting BERT Feature Extraction..."
        
        BERT_MODEL=$(find "$MODEL_DIR" -maxdepth 1 -type d | tail -n 1)
        
        if [ -z "$BERT_MODEL" ] || [ "$BERT_MODEL" = "$MODEL_DIR" ]; then
            log_error "No BERT model found in $MODEL_DIR"
            exit 1
        fi
        
        log_info "Using model: $BERT_MODEL"
        
        log_info "To extract features, use:"
        echo ""
        echo "python3 extract_features.py \\"
        echo "  --input_file=$DATA_DIR/input.txt \\"
        echo "  --output_file=$OUTPUT_DIR/output.jsonl \\"
        echo "  --vocab_file=$BERT_MODEL/vocab.txt \\"
        echo "  --bert_config_file=$BERT_MODEL/bert_config.json \\"
        echo "  --init_checkpoint=$BERT_MODEL/bert_model.ckpt \\"
        echo "  --layers=-1,-2,-3,-4 \\"
        echo "  --max_seq_length=128 \\"
        echo "  --batch_size=8"
        ;;
        
    *)
        log_error "Unknown mode: $MODE"
        log_error "Available modes: classifier, squad, pretraining, extract"
        exit 1
        ;;
esac

log_success "=========================================="
log_success "Application started successfully!"
log_success "Mode: $MODE"
log_success "=========================================="

echo ""
log_info "Logs will be written to: logs/"
log_info "Output will be written to: $OUTPUT_DIR/"

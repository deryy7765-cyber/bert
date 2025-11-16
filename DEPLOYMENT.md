# BERT Deployment Guide

This guide provides comprehensive instructions for deploying the BERT project using the provided deployment scripts.

## Table of Contents

1. [Prerequisites](#prerequisites)
2. [Quick Start](#quick-start)
3. [Deployment Scripts](#deployment-scripts)
4. [Configuration](#configuration)
5. [Usage Examples](#usage-examples)
6. [Troubleshooting](#troubleshooting)
7. [Best Practices](#best-practices)

## Prerequisites

- **Operating System**: Amazon Linux 2023 (or compatible Linux distribution)
- **Python**: Python 3.x (pre-installed on Amazon Linux 2023)
- **Package Manager**: dnf (for Amazon Linux 2023)
- **Disk Space**: At least 5GB free space for models and data
- **Memory**: Minimum 8GB RAM (16GB+ recommended for BERT-Large)

## Quick Start

### 1. Initial Setup

```bash
# Make scripts executable
chmod +x setup.sh deploy.sh start.sh health_check.sh rollback.sh

# Run setup script
./setup.sh

# For GPU support (if available)
./setup.sh --gpu
```

### 2. Configure Environment

```bash
# Copy environment template
cp .env.example .env

# Edit configuration (optional)
nano .env
```

### 3. Deploy

```bash
# Deploy to development environment
./deploy.sh

# Deploy to production
./deploy.sh --env production

# Deploy without running tests
./deploy.sh --skip-tests
```

### 4. Verify Deployment

```bash
# Run health checks
./health_check.sh
```

## Deployment Scripts

### setup.sh

**Purpose**: Sets up the Python environment and installs dependencies.

**Usage**:
```bash
./setup.sh [OPTIONS]

Options:
  --gpu     Install TensorFlow GPU version instead of CPU version
```

**What it does**:
- Checks Python and pip installation
- Creates a virtual environment
- Installs TensorFlow and dependencies
- Creates necessary directories
- Sets script permissions

**Example**:
```bash
# Standard setup (CPU)
./setup.sh

# Setup with GPU support
./setup.sh --gpu
```

### deploy.sh

**Purpose**: Deploys the BERT application with configuration and validation.

**Usage**:
```bash
./deploy.sh [OPTIONS]

Options:
  --env ENV           Set environment (development|staging|production)
  --skip-tests        Skip running tests during deployment
  --no-backup         Disable automatic backup before deployment
```

**What it does**:
- Activates virtual environment
- Loads environment variables
- Creates backup of current deployment
- Runs tests (unless skipped)
- Downloads pre-trained models (if configured)
- Validates deployment
- Creates deployment markers

**Examples**:
```bash
# Deploy to development (default)
./deploy.sh

# Deploy to production with all checks
./deploy.sh --env production

# Quick deployment without tests
./deploy.sh --skip-tests

# Deploy without creating backup
./deploy.sh --no-backup
```

### start.sh

**Purpose**: Provides commands to start BERT application in different modes.

**Usage**:
```bash
./start.sh [OPTIONS]

Options:
  --mode MODE         Application mode (classifier|squad|pretraining|extract)
  --task TASK         Task name (for classifier mode)
  --data-dir DIR      Data directory path
  --output-dir DIR    Output directory path
  --model-dir DIR     Model directory path
```

**Modes**:
- **classifier**: Run text classification tasks (MRPC, CoLA, SST-2, etc.)
- **squad**: Run SQuAD question answering
- **pretraining**: Run BERT pre-training
- **extract**: Extract BERT features

**Examples**:
```bash
# Start classifier mode
./start.sh --mode classifier --task MRPC

# Start SQuAD mode
./start.sh --mode squad

# Start feature extraction
./start.sh --mode extract

# Start pre-training
./start.sh --mode pretraining
```

### health_check.sh

**Purpose**: Performs comprehensive health checks on the deployment.

**Usage**:
```bash
./health_check.sh
```

**What it checks**:
- Virtual environment existence
- Python installation
- TensorFlow installation
- Required Python modules
- Required files
- Directory structure
- Deployment status
- Model availability
- Disk space
- Memory usage
- Log files

**Example**:
```bash
# Run health check
./health_check.sh

# Check exit code
echo $?  # 0 = success, 1 = failure
```

### rollback.sh

**Purpose**: Rolls back to a previous deployment backup.

**Usage**:
```bash
./rollback.sh [BACKUP_DIRECTORY]

# List available backups
./rollback.sh

# Rollback to specific backup
./rollback.sh backups/backup_20231116_120000
```

**What it does**:
- Lists available backups (if no argument provided)
- Creates backup of current state
- Restores models and output from specified backup
- Updates rollback timestamp

**Example**:
```bash
# List available backups
./rollback.sh

# Rollback to specific backup
./rollback.sh backups/backup_20231116_120000

# Verify rollback
./health_check.sh
```

## Configuration

### Environment Variables

Configuration is managed through the `.env` file. Copy `.env.example` to `.env` and customize:

```bash
cp .env.example .env
```

#### Key Configuration Options

**General**:
- `ENVIRONMENT`: Deployment environment (development/staging/production)
- `PROJECT_NAME`: Project identifier

**Model**:
- `BERT_MODEL_URL`: URL to download pre-trained model
- `MODEL_DIR`: Directory for storing models
- `DEFAULT_MODEL`: Default model to use

**Training**:
- `MAX_SEQ_LENGTH`: Maximum sequence length (default: 128)
- `TRAIN_BATCH_SIZE`: Training batch size (default: 32)
- `LEARNING_RATE`: Learning rate (default: 2e-5)
- `NUM_TRAIN_EPOCHS`: Number of training epochs (default: 3.0)

**TensorFlow**:
- `USE_GPU`: Enable GPU support (true/false)
- `GPU_MEMORY_FRACTION`: GPU memory allocation (0.0-1.0)
- `TF_CPP_MIN_LOG_LEVEL`: TensorFlow log level (0-3)

### Python Configuration Module

Use `deploy_config.py` for programmatic configuration access:

```python
from deploy_config import config

# Access configuration
print(config.MODEL_DIR)
print(config.TRAIN_BATCH_SIZE)

# Get model paths
vocab_file = config.get_vocab_file()
config_file = config.get_config_file()
checkpoint = config.get_checkpoint_file()

# Validate configuration
if config.validate():
    print("Configuration is valid")

# Print configuration
config.print_config()
```

## Usage Examples

### Example 1: Complete Deployment Workflow

```bash
# 1. Initial setup
./setup.sh

# 2. Configure environment
cp .env.example .env
# Edit .env to set BERT_MODEL_URL

# 3. Deploy
./deploy.sh --env production

# 4. Verify deployment
./health_check.sh

# 5. Start application
./start.sh --mode classifier --task MRPC
```

### Example 2: Download and Use Pre-trained Model

```bash
# Set model URL in .env
echo "BERT_MODEL_URL=https://storage.googleapis.com/bert_models/2018_10_18/uncased_L-12_H-768_A-12.zip" >> .env

# Deploy (will download model automatically)
./deploy.sh

# Verify model downloaded
ls -la models/
```

### Example 3: Run Classifier Training

```bash
# Activate virtual environment
source venv/bin/activate

# Set environment variables
export BERT_BASE_DIR=models/uncased_L-12_H-768_A-12
export GLUE_DIR=data/glue

# Run classifier
python3 run_classifier.py \
  --task_name=MRPC \
  --do_train=true \
  --do_eval=true \
  --data_dir=$GLUE_DIR/MRPC \
  --vocab_file=$BERT_BASE_DIR/vocab.txt \
  --bert_config_file=$BERT_BASE_DIR/bert_config.json \
  --init_checkpoint=$BERT_BASE_DIR/bert_model.ckpt \
  --max_seq_length=128 \
  --train_batch_size=32 \
  --learning_rate=2e-5 \
  --num_train_epochs=3.0 \
  --output_dir=output/mrpc_output/
```

### Example 4: Run SQuAD Training

```bash
# Activate virtual environment
source venv/bin/activate

# Set environment variables
export BERT_BASE_DIR=models/uncased_L-12_H-768_A-12
export SQUAD_DIR=data/squad

# Run SQuAD
python3 run_squad.py \
  --vocab_file=$BERT_BASE_DIR/vocab.txt \
  --bert_config_file=$BERT_BASE_DIR/bert_config.json \
  --init_checkpoint=$BERT_BASE_DIR/bert_model.ckpt \
  --do_train=True \
  --train_file=$SQUAD_DIR/train-v1.1.json \
  --do_predict=True \
  --predict_file=$SQUAD_DIR/dev-v1.1.json \
  --train_batch_size=12 \
  --learning_rate=3e-5 \
  --num_train_epochs=2.0 \
  --max_seq_length=384 \
  --doc_stride=128 \
  --output_dir=output/squad_output/
```

### Example 5: Extract Features

```bash
# Activate virtual environment
source venv/bin/activate

# Create input file
echo 'Who was Jim Henson ? ||| Jim Henson was a puppeteer' > data/input.txt

# Extract features
python3 extract_features.py \
  --input_file=data/input.txt \
  --output_file=output/output.jsonl \
  --vocab_file=models/uncased_L-12_H-768_A-12/vocab.txt \
  --bert_config_file=models/uncased_L-12_H-768_A-12/bert_config.json \
  --init_checkpoint=models/uncased_L-12_H-768_A-12/bert_model.ckpt \
  --layers=-1,-2,-3,-4 \
  --max_seq_length=128 \
  --batch_size=8
```

## Troubleshooting

### Common Issues

#### 1. Virtual Environment Not Found

**Error**: `Virtual environment not found`

**Solution**:
```bash
./setup.sh
```

#### 2. TensorFlow Import Error

**Error**: `ModuleNotFoundError: No module named 'tensorflow'`

**Solution**:
```bash
source venv/bin/activate
pip install tensorflow>=1.11.0
```

#### 3. Out of Memory Error

**Error**: `ResourceExhaustedError: OOM when allocating tensor`

**Solutions**:
- Reduce batch size in `.env`:
  ```bash
  TRAIN_BATCH_SIZE=16  # or smaller
  ```
- Reduce sequence length:
  ```bash
  MAX_SEQ_LENGTH=64  # or smaller
  ```
- Use BERT-Base instead of BERT-Large
- Enable GPU memory fraction:
  ```bash
  GPU_MEMORY_FRACTION=0.7
  ```

#### 4. Model Not Found

**Error**: `No BERT model found in models/`

**Solutions**:
- Download model manually:
  ```bash
  cd models
  wget https://storage.googleapis.com/bert_models/2018_10_18/uncased_L-12_H-768_A-12.zip
  unzip uncased_L-12_H-768_A-12.zip
  cd ..
  ```
- Or set `BERT_MODEL_URL` in `.env` and redeploy

#### 5. Permission Denied

**Error**: `Permission denied: ./deploy.sh`

**Solution**:
```bash
chmod +x *.sh
```

#### 6. Tests Failing

**Error**: Tests fail during deployment

**Solutions**:
- Check TensorFlow installation
- Skip tests temporarily:
  ```bash
  ./deploy.sh --skip-tests
  ```
- Review test output in logs

### Checking Logs

```bash
# View deployment logs
tail -f logs/deploy.log

# View application logs
tail -f logs/*.log

# Search for errors
grep -r "ERROR" logs/
```

## Best Practices

### 1. Environment Management

- Always use virtual environments
- Keep `.env` file secure (don't commit to git)
- Use different configurations for different environments
- Document custom configuration changes

### 2. Model Management

- Store models in a dedicated directory
- Use version control for model tracking
- Keep backups of fine-tuned models
- Document model provenance

### 3. Deployment

- Always run health checks after deployment
- Create backups before major changes
- Test in development before production
- Monitor resource usage (disk, memory)

### 4. Performance Optimization

- Adjust batch size based on available memory
- Use appropriate sequence lengths
- Enable GPU if available
- Consider using BERT-Base for faster training

### 5. Monitoring

- Regularly check logs for errors
- Monitor disk space usage
- Track model performance metrics
- Set up automated health checks

### 6. Backup and Recovery

- Enable automatic backups
- Test rollback procedures
- Keep multiple backup versions
- Document recovery procedures

### 7. Security

- Keep dependencies updated
- Secure API keys and credentials
- Use environment variables for sensitive data
- Restrict file permissions appropriately

## Additional Resources

- [BERT Paper](https://arxiv.org/abs/1810.04805)
- [BERT GitHub Repository](https://github.com/google-research/bert)
- [TensorFlow Documentation](https://www.tensorflow.org/api_docs)
- [GLUE Benchmark](https://gluebenchmark.com/)
- [SQuAD Dataset](https://rajpurkar.github.io/SQuAD-explorer/)

## Support

For issues or questions:
1. Check the troubleshooting section
2. Review logs in `logs/` directory
3. Run `./health_check.sh` for diagnostics
4. Consult the main README.md for BERT-specific information

## License

This deployment configuration follows the same Apache 2.0 license as the BERT project.

# BERT Deployment Quick Start Guide

This is a quick reference guide for deploying the BERT project. For detailed documentation, see [DEPLOYMENT.md](DEPLOYMENT.md).

## 🚀 Quick Setup (3 Steps)

### Step 1: Setup Environment
```bash
chmod +x *.sh
./setup.sh
```

### Step 2: Configure (Optional)
```bash
cp .env.example .env
# Edit .env if needed
```

### Step 3: Deploy
```bash
./deploy.sh
```

## 📋 Common Commands

### Using Shell Scripts

```bash
# Setup
./setup.sh                    # Initial setup
./setup.sh --gpu              # Setup with GPU support

# Deploy
./deploy.sh                   # Deploy to development
./deploy.sh --env production  # Deploy to production
./deploy.sh --skip-tests      # Quick deploy without tests

# Health Check
./health_check.sh             # Verify deployment

# Start Application
./start.sh --mode classifier  # Start classifier
./start.sh --mode squad       # Start SQuAD
./start.sh --mode extract     # Extract features

# Rollback
./rollback.sh                 # List backups
./rollback.sh backups/backup_YYYYMMDD_HHMMSS  # Rollback to specific backup
```

### Using Makefile (Recommended)

```bash
# Setup
make setup                    # Initial setup
make setup-gpu                # Setup with GPU

# Deploy
make deploy                   # Deploy to development
make deploy-prod              # Deploy to production
make deploy-quick             # Quick deploy

# Operations
make health-check             # Run health checks
make status                   # Show deployment status
make info                     # Show system info
make logs                     # View recent logs

# Start Application
make start-classifier         # Start classifier
make start-squad              # Start SQuAD
make start-extract            # Extract features

# Utilities
make test                     # Run tests
make validate-config          # Validate configuration
make clean                    # Clean caches
make download-model           # Download BERT-Base
make download-model-large     # Download BERT-Large

# Help
make help                     # Show all commands
```

## 📦 Download Pre-trained Models

### Option 1: Using Makefile
```bash
make download-model           # BERT-Base (110M params)
make download-model-large     # BERT-Large (340M params)
```

### Option 2: Manual Download
```bash
# BERT-Base Uncased
cd models
wget https://storage.googleapis.com/bert_models/2018_10_18/uncased_L-12_H-768_A-12.zip
unzip uncased_L-12_H-768_A-12.zip
rm uncased_L-12_H-768_A-12.zip
cd ..
```

### Option 3: Automatic Download
```bash
# Add to .env file
echo "BERT_MODEL_URL=https://storage.googleapis.com/bert_models/2018_10_18/uncased_L-12_H-768_A-12.zip" >> .env

# Deploy (will download automatically)
./deploy.sh
```

## 🎯 Common Use Cases

### 1. Text Classification (MRPC)

```bash
# Activate environment
source venv/bin/activate

# Run classifier
python3 run_classifier.py \
  --task_name=MRPC \
  --do_train=true \
  --do_eval=true \
  --data_dir=data/MRPC \
  --vocab_file=models/uncased_L-12_H-768_A-12/vocab.txt \
  --bert_config_file=models/uncased_L-12_H-768_A-12/bert_config.json \
  --init_checkpoint=models/uncased_L-12_H-768_A-12/bert_model.ckpt \
  --max_seq_length=128 \
  --train_batch_size=32 \
  --learning_rate=2e-5 \
  --num_train_epochs=3.0 \
  --output_dir=output/mrpc_output/
```

### 2. Question Answering (SQuAD)

```bash
# Activate environment
source venv/bin/activate

# Run SQuAD
python3 run_squad.py \
  --vocab_file=models/uncased_L-12_H-768_A-12/vocab.txt \
  --bert_config_file=models/uncased_L-12_H-768_A-12/bert_config.json \
  --init_checkpoint=models/uncased_L-12_H-768_A-12/bert_model.ckpt \
  --do_train=True \
  --train_file=data/squad/train-v1.1.json \
  --do_predict=True \
  --predict_file=data/squad/dev-v1.1.json \
  --train_batch_size=12 \
  --learning_rate=3e-5 \
  --num_train_epochs=2.0 \
  --max_seq_length=384 \
  --doc_stride=128 \
  --output_dir=output/squad_output/
```

### 3. Feature Extraction

```bash
# Activate environment
source venv/bin/activate

# Create input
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

## 🔧 Configuration

### Key Environment Variables

```bash
# Model
BERT_MODEL_URL=https://storage.googleapis.com/bert_models/2018_10_18/uncased_L-12_H-768_A-12.zip
MODEL_DIR=models
DEFAULT_MODEL=uncased_L-12_H-768_A-12

# Training
MAX_SEQ_LENGTH=128
TRAIN_BATCH_SIZE=32
LEARNING_RATE=2e-5
NUM_TRAIN_EPOCHS=3.0

# TensorFlow
USE_GPU=false
GPU_MEMORY_FRACTION=0.9
TF_CPP_MIN_LOG_LEVEL=1
```

## 🐛 Troubleshooting

### Virtual Environment Not Found
```bash
./setup.sh
```

### TensorFlow Not Installed
```bash
source venv/bin/activate
pip install tensorflow>=1.11.0
```

### Out of Memory
```bash
# Reduce batch size in .env
TRAIN_BATCH_SIZE=16
MAX_SEQ_LENGTH=64
```

### Model Not Found
```bash
make download-model
# or
./deploy.sh  # if BERT_MODEL_URL is set in .env
```

### Permission Denied
```bash
chmod +x *.sh
```

## 📊 Monitoring

### Check Status
```bash
make status                   # Deployment status
make health-check             # Health checks
make info                     # System info
```

### View Logs
```bash
make logs                     # Recent logs
make logs-follow              # Follow logs
tail -f logs/deploy.log       # Deployment logs
```

### Check Resources
```bash
df -h .                       # Disk space
free -h                       # Memory
nvidia-smi                    # GPU (if available)
```

## 📚 Available Models

### BERT-Base (Recommended for most tasks)
- **Uncased**: `uncased_L-12_H-768_A-12` (110M params)
- **Cased**: `cased_L-12_H-768_A-12` (110M params)

### BERT-Large (Requires more resources)
- **Uncased**: `uncased_L-24_H-1024_A-16` (340M params)
- **Cased**: `cased_L-24_H-1024_A-16` (340M params)

### Multilingual
- **Cased**: `multi_cased_L-12_H-768_A-12` (110M params, 104 languages)

### Chinese
- **Chinese**: `chinese_L-12_H-768_A-12` (110M params)

## 🔗 Quick Links

- [Full Deployment Guide](DEPLOYMENT.md)
- [BERT Paper](https://arxiv.org/abs/1810.04805)
- [BERT GitHub](https://github.com/google-research/bert)
- [TensorFlow Docs](https://www.tensorflow.org/)

## 💡 Tips

1. **Start Small**: Use BERT-Base before trying BERT-Large
2. **Reduce Batch Size**: If you get OOM errors
3. **Use GPU**: Much faster training if available
4. **Monitor Resources**: Keep an eye on disk and memory
5. **Backup Regularly**: Enable automatic backups
6. **Test First**: Always test in development before production

## 🆘 Getting Help

```bash
# Show available commands
make help

# Run health checks
make health-check

# Check logs
make logs

# Validate configuration
make validate-config
```

For detailed documentation, see [DEPLOYMENT.md](DEPLOYMENT.md).

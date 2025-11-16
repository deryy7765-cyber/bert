#!/usr/bin/env python3
"""
BERT Deployment Configuration Module

This module provides configuration management for BERT deployment.
It loads configuration from environment variables and provides
default values for all settings.

Usage:
    from deploy_config import config
    
    print(config.MODEL_DIR)
    print(config.TRAIN_BATCH_SIZE)
"""

import os
from typing import Optional


class DeploymentConfig:
    """Configuration class for BERT deployment."""
    
    def __init__(self):
        """Initialize configuration from environment variables."""
        
        # General Configuration
        self.ENVIRONMENT = os.getenv('ENVIRONMENT', 'development')
        self.PROJECT_NAME = os.getenv('PROJECT_NAME', 'bert-deployment')
        
        # Model Configuration
        self.BERT_MODEL_URL = os.getenv('BERT_MODEL_URL', '')
        self.MODEL_DIR = os.getenv('MODEL_DIR', 'models')
        self.DEFAULT_MODEL = os.getenv('DEFAULT_MODEL', '')
        
        # Data Configuration
        self.DATA_DIR = os.getenv('DATA_DIR', 'data')
        self.OUTPUT_DIR = os.getenv('OUTPUT_DIR', 'output')
        
        # Training Configuration
        self.MAX_SEQ_LENGTH = int(os.getenv('MAX_SEQ_LENGTH', '128'))
        self.TRAIN_BATCH_SIZE = int(os.getenv('TRAIN_BATCH_SIZE', '32'))
        self.LEARNING_RATE = float(os.getenv('LEARNING_RATE', '2e-5'))
        self.NUM_TRAIN_EPOCHS = float(os.getenv('NUM_TRAIN_EPOCHS', '3.0'))
        
        # TensorFlow Configuration
        self.TF_CPP_MIN_LOG_LEVEL = os.getenv('TF_CPP_MIN_LOG_LEVEL', '1')
        self.USE_GPU = os.getenv('USE_GPU', 'false').lower() == 'true'
        self.GPU_MEMORY_FRACTION = float(os.getenv('GPU_MEMORY_FRACTION', '0.9'))
        
        # Logging Configuration
        self.LOG_DIR = os.getenv('LOG_DIR', 'logs')
        self.LOG_LEVEL = os.getenv('LOG_LEVEL', 'INFO')
        
        # Task-Specific Configuration
        self.TASK_NAME = os.getenv('TASK_NAME', 'MRPC')
        self.SQUAD_VERSION = os.getenv('SQUAD_VERSION', '1.1')
        self.DOC_STRIDE = int(os.getenv('DOC_STRIDE', '128'))
        
        # Performance Configuration
        self.NUM_WORKERS = int(os.getenv('NUM_WORKERS', '4'))
        self.USE_MIXED_PRECISION = os.getenv('USE_MIXED_PRECISION', 'false').lower() == 'true'
        
        # Backup Configuration
        self.ENABLE_BACKUPS = os.getenv('ENABLE_BACKUPS', 'true').lower() == 'true'
        self.BACKUP_DIR = os.getenv('BACKUP_DIR', 'backups')
        self.MAX_BACKUPS = int(os.getenv('MAX_BACKUPS', '5'))
        
        # Monitoring Configuration
        self.ENABLE_HEALTH_CHECKS = os.getenv('ENABLE_HEALTH_CHECKS', 'true').lower() == 'true'
        self.HEALTH_CHECK_INTERVAL = int(os.getenv('HEALTH_CHECK_INTERVAL', '300'))
        
        # Cloud Configuration
        self.TPU_NAME = os.getenv('TPU_NAME', '')
        self.GCS_BUCKET = os.getenv('GCS_BUCKET', '')
        
        # Advanced Configuration
        self.ENABLE_XLA = os.getenv('ENABLE_XLA', 'false').lower() == 'true'
        self.ENABLE_PROFILING = os.getenv('ENABLE_PROFILING', 'false').lower() == 'true'
        self.RANDOM_SEED = int(os.getenv('RANDOM_SEED', '42'))
        
        # Set TensorFlow log level
        os.environ['TF_CPP_MIN_LOG_LEVEL'] = self.TF_CPP_MIN_LOG_LEVEL
    
    def get_model_path(self, model_name: Optional[str] = None) -> str:
        """
        Get the full path to a model directory.
        
        Args:
            model_name: Name of the model. If None, uses DEFAULT_MODEL.
        
        Returns:
            Full path to the model directory.
        """
        if model_name is None:
            model_name = self.DEFAULT_MODEL
        
        if not model_name:
            raise ValueError("No model name specified and DEFAULT_MODEL is not set")
        
        return os.path.join(self.MODEL_DIR, model_name)
    
    def get_vocab_file(self, model_name: Optional[str] = None) -> str:
        """
        Get the path to the vocabulary file.
        
        Args:
            model_name: Name of the model. If None, uses DEFAULT_MODEL.
        
        Returns:
            Path to vocab.txt file.
        """
        model_path = self.get_model_path(model_name)
        return os.path.join(model_path, 'vocab.txt')
    
    def get_config_file(self, model_name: Optional[str] = None) -> str:
        """
        Get the path to the BERT config file.
        
        Args:
            model_name: Name of the model. If None, uses DEFAULT_MODEL.
        
        Returns:
            Path to bert_config.json file.
        """
        model_path = self.get_model_path(model_name)
        return os.path.join(model_path, 'bert_config.json')
    
    def get_checkpoint_file(self, model_name: Optional[str] = None) -> str:
        """
        Get the path to the model checkpoint.
        
        Args:
            model_name: Name of the model. If None, uses DEFAULT_MODEL.
        
        Returns:
            Path to bert_model.ckpt file.
        """
        model_path = self.get_model_path(model_name)
        return os.path.join(model_path, 'bert_model.ckpt')
    
    def get_data_dir(self, task_name: Optional[str] = None) -> str:
        """
        Get the data directory for a specific task.
        
        Args:
            task_name: Name of the task. If None, uses TASK_NAME.
        
        Returns:
            Path to the task data directory.
        """
        if task_name is None:
            task_name = self.TASK_NAME
        
        return os.path.join(self.DATA_DIR, task_name)
    
    def get_output_dir(self, task_name: Optional[str] = None) -> str:
        """
        Get the output directory for a specific task.
        
        Args:
            task_name: Name of the task. If None, uses TASK_NAME.
        
        Returns:
            Path to the task output directory.
        """
        if task_name is None:
            task_name = self.TASK_NAME
        
        output_dir = os.path.join(self.OUTPUT_DIR, f"{task_name}_output")
        
        # Create directory if it doesn't exist
        os.makedirs(output_dir, exist_ok=True)
        
        return output_dir
    
    def validate(self) -> bool:
        """
        Validate the configuration.
        
        Returns:
            True if configuration is valid, False otherwise.
        """
        errors = []
        
        # Check if required directories exist or can be created
        for directory in [self.MODEL_DIR, self.DATA_DIR, self.OUTPUT_DIR, self.LOG_DIR]:
            if not os.path.exists(directory):
                try:
                    os.makedirs(directory, exist_ok=True)
                except Exception as e:
                    errors.append(f"Cannot create directory {directory}: {e}")
        
        # Validate numeric ranges
        if self.MAX_SEQ_LENGTH <= 0 or self.MAX_SEQ_LENGTH > 512:
            errors.append(f"MAX_SEQ_LENGTH must be between 1 and 512, got {self.MAX_SEQ_LENGTH}")
        
        if self.TRAIN_BATCH_SIZE <= 0:
            errors.append(f"TRAIN_BATCH_SIZE must be positive, got {self.TRAIN_BATCH_SIZE}")
        
        if self.LEARNING_RATE <= 0:
            errors.append(f"LEARNING_RATE must be positive, got {self.LEARNING_RATE}")
        
        if self.NUM_TRAIN_EPOCHS <= 0:
            errors.append(f"NUM_TRAIN_EPOCHS must be positive, got {self.NUM_TRAIN_EPOCHS}")
        
        if self.GPU_MEMORY_FRACTION <= 0 or self.GPU_MEMORY_FRACTION > 1:
            errors.append(f"GPU_MEMORY_FRACTION must be between 0 and 1, got {self.GPU_MEMORY_FRACTION}")
        
        # Print errors if any
        if errors:
            print("Configuration validation errors:")
            for error in errors:
                print(f"  - {error}")
            return False
        
        return True
    
    def print_config(self):
        """Print the current configuration."""
        print("=" * 60)
        print("BERT Deployment Configuration")
        print("=" * 60)
        print(f"Environment: {self.ENVIRONMENT}")
        print(f"Project Name: {self.PROJECT_NAME}")
        print()
        print("Model Configuration:")
        print(f"  Model Directory: {self.MODEL_DIR}")
        print(f"  Default Model: {self.DEFAULT_MODEL or 'Not set'}")
        print()
        print("Data Configuration:")
        print(f"  Data Directory: {self.DATA_DIR}")
        print(f"  Output Directory: {self.OUTPUT_DIR}")
        print()
        print("Training Configuration:")
        print(f"  Max Sequence Length: {self.MAX_SEQ_LENGTH}")
        print(f"  Train Batch Size: {self.TRAIN_BATCH_SIZE}")
        print(f"  Learning Rate: {self.LEARNING_RATE}")
        print(f"  Number of Epochs: {self.NUM_TRAIN_EPOCHS}")
        print()
        print("TensorFlow Configuration:")
        print(f"  Use GPU: {self.USE_GPU}")
        print(f"  GPU Memory Fraction: {self.GPU_MEMORY_FRACTION}")
        print(f"  Log Level: {self.TF_CPP_MIN_LOG_LEVEL}")
        print()
        print("Task Configuration:")
        print(f"  Task Name: {self.TASK_NAME}")
        print(f"  SQuAD Version: {self.SQUAD_VERSION}")
        print("=" * 60)


# Global configuration instance
config = DeploymentConfig()


if __name__ == '__main__':
    """Run configuration validation and print config when executed directly."""
    print("Validating configuration...")
    if config.validate():
        print("✓ Configuration is valid\n")
        config.print_config()
    else:
        print("✗ Configuration validation failed")
        exit(1)

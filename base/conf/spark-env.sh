#!/bin/bash

# Spark environment configuration for Docker cluster

# Java home
export JAVA_HOME=/usr/lib/jvm/java-11-openjdk-amd64

# Hadoop configuration
export HADOOP_CONF_DIR=/etc/hadoop
export HADOOP_HOME=/opt/hadoop-3.3.6

# Spark home
export SPARK_HOME=/opt/spark-3.4.3-bin-hadoop3

# Python
export PYSPARK_PYTHON=python3
export PYSPARK_DRIVER_PYTHON=python3

# YARN configuration
export HADOOP_YARN_HOME=$HADOOP_HOME
export YARN_CONF_DIR=$HADOOP_CONF_DIR

# Spark master
export SPARK_MASTER_HOST=0.0.0.0
export SPARK_MASTER_PORT=7077
export SPARK_MASTER_WEBUI_PORT=8080

# Logging
export SPARK_LOG_DIR=/opt/spark-3.4.3-bin-hadoop3/logs
export SPARK_WORKER_DIR=/opt/spark-3.4.3-bin-hadoop3/work

# Memory settings
export SPARK_DRIVER_MEMORY=1g
export SPARK_EXECUTOR_MEMORY=1g

# Network settings for Docker
export SPARK_LOCAL_IP=0.0.0.0

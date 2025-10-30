#!/bin/bash

# Start SSH service
service ssh start

# Wait for namenode to be ready
echo "Waiting for namenode to be ready..."
while ! nc -z namenode 9000; do
  sleep 1
done
echo "Namenode is ready!"

# Start ResourceManager
echo "Starting ResourceManager..."
$HADOOP_HOME/bin/yarn --daemon start resourcemanager

# Keep container running
tail -f $HADOOP_HOME/logs/*.log

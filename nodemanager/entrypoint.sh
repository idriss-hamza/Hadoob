#!/bin/bash

# Start SSH service
service ssh start

# Wait for resourcemanager to be ready
echo "Waiting for resourcemanager to be ready..."
while ! nc -z resourcemanager 8088; do
  sleep 1
done
echo "ResourceManager is ready!"

# Start NodeManager
echo "Starting NodeManager..."
$HADOOP_HOME/bin/yarn --daemon start nodemanager

# Keep container running
tail -f $HADOOP_HOME/logs/*.log

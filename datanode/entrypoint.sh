#!/bin/bash

# Start SSH service
service ssh start

# Wait for namenode to be ready
echo "Waiting for namenode to be ready..."
while ! nc -z namenode 9000; do
  sleep 1
done
echo "Namenode is ready!"

# Format HDFS if this is the first time (only on namenode, but we need to wait)
# This is handled by the namenode entrypoint

# Start DataNode
echo "Starting DataNode..."
$HADOOP_HOME/bin/hdfs --daemon start datanode

# Keep container running
tail -f $HADOOP_HOME/logs/*.log

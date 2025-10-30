#!/bin/bash

# Start SSH service
service ssh start

# Format HDFS if this is the first time
if [ ! -d "/hadoop/dfs/name/current" ]; then
    echo "Formatting HDFS..."
    $HADOOP_HOME/bin/hdfs namenode -format -force
fi

# Start NameNode
echo "Starting NameNode..."
$HADOOP_HOME/bin/hdfs --daemon start namenode

# Wait a bit for namenode to start
sleep 10

# Create necessary directories in HDFS
echo "Creating HDFS directories..."
$HADOOP_HOME/bin/hdfs dfs -mkdir -p /tmp
$HADOOP_HOME/bin/hdfs dfs -mkdir -p /user/root
$HADOOP_HOME/bin/hdfs dfs -chmod 777 /tmp
$HADOOP_HOME/bin/hdfs dfs -chmod 777 /user/root

# Copy sample data if it exists
if [ -d "/data" ] && [ "$(ls -A /data)" ]; then
    echo "Copying sample data to HDFS..."
    $HADOOP_HOME/bin/hdfs dfs -put /data/* /tmp/ 2>/dev/null || true
fi

# Create Spark directories in HDFS
echo "Creating Spark directories in HDFS..."
$HADOOP_HOME/bin/hdfs dfs -mkdir -p /spark-logs 2>/dev/null || true
$HADOOP_HOME/bin/hdfs dfs -mkdir -p /spark 2>/dev/null || true

# Upload Spark JARs to HDFS for YARN mode
echo "Uploading Spark JARs to HDFS..."
$HADOOP_HOME/bin/hdfs dfs -mkdir -p /spark/jars 2>/dev/null || true
$HADOOP_HOME/bin/hdfs dfs -put $SPARK_HOME/jars/* /spark/jars/ 2>/dev/null || true

# Keep container running
tail -f $HADOOP_HOME/logs/*.log

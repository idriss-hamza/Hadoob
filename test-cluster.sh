#!/bin/bash

echo "=== Hadoop + Spark Cluster Test Script ==="
echo "This script will test your Docker cluster setup"
echo ""

# Function to check if a service is running
check_service() {
    local service_name=$1
    local port=$2
    local max_attempts=30
    local attempt=1
    
    echo "Checking $service_name on port $port..."
    
    while [ $attempt -le $max_attempts ]; do
        if docker exec $service_name nc -z localhost $port 2>/dev/null; then
            echo "✓ $service_name is running on port $port"
            return 0
        fi
        echo "  Attempt $attempt/$max_attempts: Waiting for $service_name..."
        sleep 2
        attempt=$((attempt + 1))
    done
    
    echo "✗ $service_name failed to start on port $port"
    return 1
}

# Function to check HDFS status
check_hdfs() {
    echo "Checking HDFS status..."
    docker exec namenode $HADOOP_HOME/bin/hdfs dfsadmin -report
    echo ""
    
    echo "Checking HDFS filesystem..."
    docker exec namenode $HADOOP_HOME/bin/hdfs dfs -ls /
    echo ""
}

# Function to check YARN status
check_yarn() {
    echo "Checking YARN status..."
    docker exec resourcemanager $HADOOP_HOME/bin/yarn node -list
    echo ""
}

# Function to test Spark
test_spark() {
    echo "Testing Spark with YARN..."
    
    # Create a simple Spark test
    docker exec namenode bash -c 'cat > /tmp/spark_test.py << EOF
from pyspark.sql import SparkSession
import sys

spark = SparkSession.builder \
    .appName("ClusterTest") \
    .master("yarn") \
    .getOrCreate()

# Create a simple DataFrame
data = [(1, "Alice"), (2, "Bob"), (3, "Charlie")]
df = spark.createDataFrame(data, ["id", "name"])

# Show the DataFrame
df.show()

# Count records
count = df.count()
print(f"Total records: {count}")

spark.stop()
EOF'

    # Run the Spark test
    echo "Running Spark test job..."
    docker exec namenode $SPARK_HOME/bin/spark-submit \
        --master yarn \
        --deploy-mode client \
        /tmp/spark_test.py
    
    echo ""
}

# Main test sequence
echo "Starting cluster tests..."
echo ""

# Check if containers are running
echo "1. Checking container status..."
docker ps --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"
echo ""

# Check individual services
echo "2. Checking individual services..."
check_service "namenode" 9000
check_service "namenode" 9870
check_service "resourcemanager" 8088
check_service "historyserver" 19888

echo ""
echo "3. Checking HDFS..."
check_hdfs

echo ""
echo "4. Checking YARN..."
check_yarn

echo ""
echo "5. Testing Spark..."
test_spark

echo ""
echo "=== Test Summary ==="
echo "If all services are running and Spark test completed successfully,"
echo "your Hadoop + Spark cluster is ready!"
echo ""
echo "Access URLs:"
echo "- HDFS NameNode UI: http://localhost:9870"
echo "- YARN ResourceManager UI: http://localhost:8088"
echo "- MapReduce History Server: http://localhost:19888"
echo ""
echo "To run Spark jobs:"
echo "docker exec -it namenode $SPARK_HOME/bin/spark-submit --master yarn --deploy-mode client your_script.py"

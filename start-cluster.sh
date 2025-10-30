#!/bin/bash

echo "=== Starting Hadoop + Spark Docker Cluster ==="
echo ""

# Check if Docker is running
if ! docker info > /dev/null 2>&1; then
    echo "Error: Docker is not running. Please start Docker first."
    exit 1
fi

# Check if docker-compose is available
if ! command -v docker-compose &> /dev/null; then
    echo "Error: docker-compose is not installed. Please install docker-compose first."
    exit 1
fi

echo "Building and starting the cluster..."
echo "This may take several minutes on first run..."
echo ""

# Build and start the cluster
docker-compose up --build -d

if [ $? -eq 0 ]; then
    echo ""
    echo "✓ Cluster started successfully!"
    echo ""
    echo "Waiting for services to initialize..."
    echo "This may take 2-3 minutes..."
    echo ""
    
    # Wait for namenode to be ready
    echo "Waiting for NameNode..."
    timeout=60
    while [ $timeout -gt 0 ]; do
        if docker exec namenode nc -z localhost 9000 2>/dev/null; then
            echo "✓ NameNode is ready!"
            break
        fi
        echo "  Still waiting... ($timeout seconds remaining)"
        sleep 5
        timeout=$((timeout - 5))
    done
    
    if [ $timeout -le 0 ]; then
        echo "⚠ Warning: NameNode may not be fully ready yet"
    fi
    
    echo ""
    echo "=== Cluster Status ==="
    docker-compose ps
    echo ""
    
    echo "=== Access URLs ==="
    echo "- HDFS NameNode UI: http://localhost:9870"
    echo "- YARN ResourceManager UI: http://localhost:8088"
    echo "- MapReduce History Server: http://localhost:19888"
    echo ""
    
    echo "=== Next Steps ==="
    echo "1. Wait 2-3 minutes for all services to fully initialize"
    echo "2. Run the test script: ./test-cluster.sh"
    echo "3. Check logs if needed: docker-compose logs -f"
    echo ""
    
    echo "To stop the cluster: docker-compose down"
    echo "To view logs: docker-compose logs -f [service_name]"
    
else
    echo ""
    echo "✗ Failed to start the cluster"
    echo "Check the logs with: docker-compose logs"
    exit 1
fi

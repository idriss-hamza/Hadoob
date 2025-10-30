# Hadoop + Spark Docker Cluster

A fully functional Hadoop + Spark cluster with 2 data nodes running in Docker containers.

## Architecture

- **NameNode**: HDFS metadata management
- **DataNode1 & DataNode2**: HDFS data storage (replication factor: 2)
- **ResourceManager**: YARN resource management
- **NodeManager1 & NodeManager2**: YARN node management
- **HistoryServer**: MapReduce job history
- **Spark**: Integrated with YARN for distributed processing

## Quick Start

1. **Build and start the cluster:**
   ```bash
   docker-compose up --build -d
   ```

2. **Wait for services to start (about 2-3 minutes):**
   ```bash
   docker-compose logs -f
   ```

3. **Test the cluster:**
   ```bash
   ./test-cluster.sh
   ```

## Access URLs

- **HDFS NameNode UI**: http://localhost:9870
- **YARN ResourceManager UI**: http://localhost:8088
- **MapReduce History Server**: http://localhost:19888

## Running Spark Jobs

### Submit a Python script:
```bash
docker exec -it namenode $SPARK_HOME/bin/spark-submit \
    --master yarn \
    --deploy-mode client \
    your_script.py
```

### Interactive PySpark shell:
```bash
docker exec -it namenode $SPARK_HOME/bin/pyspark --master yarn
```

### Scala shell:
```bash
docker exec -it namenode $SPARK_HOME/bin/spark-shell --master yarn
```

## HDFS Operations

### List files:
```bash
docker exec namenode $HADOOP_HOME/bin/hdfs dfs -ls /
```

### Upload files:
```bash
docker exec namenode $HADOOP_HOME/bin/hdfs dfs -put local_file.txt /path/in/hdfs
```

### Download files:
```bash
docker exec namenode $HADOOP_HOME/bin/hdfs dfs -get /path/in/hdfs local_file.txt
```

## Sample Data

The cluster automatically copies any files from the `./Data` directory to HDFS `/tmp/` on startup.

## Configuration

- **HDFS Replication**: 2 (configured for 2 data nodes)
- **Spark Master**: YARN
- **Memory per executor**: 1GB
- **Cores per executor**: 1
- **Number of executors**: 2

## Troubleshooting

1. **Check container status:**
   ```bash
   docker-compose ps
   ```

2. **View logs:**
   ```bash
   docker-compose logs [service_name]
   ```

3. **Restart a service:**
   ```bash
   docker-compose restart [service_name]
   ```

4. **Clean restart:**
   ```bash
   docker-compose down -v
   docker-compose up --build -d
   ```

## Stopping the Cluster

```bash
docker-compose down
```

To also remove volumes (this will delete all HDFS data):
```bash
docker-compose down -v
```

## Example Spark Job

Create a file `word_count.py`:

```python
from pyspark.sql import SparkSession

spark = SparkSession.builder \
    .appName("WordCount") \
    .master("yarn") \
    .getOrCreate()

# Read text file from HDFS
text_file = spark.sparkContext.textFile("hdfs://namenode:9000/tmp/purchases.txt")

# Count words
word_counts = text_file.flatMap(lambda line: line.split(" ")) \
    .map(lambda word: (word, 1)) \
    .reduceByKey(lambda a, b: a + b)

# Show results
word_counts.collect()

spark.stop()
```

Run it:
```bash
docker exec namenode $SPARK_HOME/bin/spark-submit \
    --master yarn \
    --deploy-mode client \
    word_count.py
```

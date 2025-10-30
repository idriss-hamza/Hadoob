#!/usr/bin/env python3
"""
Example Spark job for the Hadoop + Spark Docker cluster
This job processes the purchases.txt file and performs word count analysis
"""

from pyspark.sql import SparkSession
import sys

def main():
    # Create Spark session
    spark = SparkSession.builder \
        .appName("PurchaseAnalysis") \
        .master("yarn") \
        .getOrCreate()
    
    print("Spark session created successfully!")
    print(f"Spark version: {spark.version}")
    print(f"Master: {spark.conf.get('spark.master')}")
    
    try:
        # Read the purchases.txt file from HDFS
        print("\nReading purchases.txt from HDFS...")
        text_file = spark.sparkContext.textFile("hdfs://namenode:9000/tmp/purchases.txt")
        
        # Get total number of lines
        total_lines = text_file.count()
        print(f"Total lines in file: {total_lines}")
        
        # Show first few lines
        print("\nFirst 5 lines:")
        for line in text_file.take(5):
            print(f"  {line}")
        
        # Perform word count analysis
        print("\nPerforming word count analysis...")
        word_counts = text_file.flatMap(lambda line: line.split(" ")) \
            .map(lambda word: (word.strip().lower(), 1)) \
            .reduceByKey(lambda a, b: a + b) \
            .sortBy(lambda x: x[1], ascending=False)
        
        # Show top 10 most frequent words
        print("\nTop 10 most frequent words:")
        for word, count in word_counts.take(10):
            print(f"  {word}: {count}")
        
        # Save results to HDFS
        print("\nSaving results to HDFS...")
        word_counts.saveAsTextFile("hdfs://namenode:9000/tmp/word_count_results")
        
        print("\nJob completed successfully!")
        
    except Exception as e:
        print(f"Error during job execution: {e}")
        sys.exit(1)
    
    finally:
        spark.stop()
        print("Spark session stopped.")

if __name__ == "__main__":
    main()

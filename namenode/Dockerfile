FROM debian:latest

##### Install Java and other dependencies ##########

RUN apt-get update && apt-get install -y --no-install-recommends \
    openjdk-11-jdk \
    net-tools \
    curl \
    netcat \
    libsnappy-dev \
    wget \
    openssh-server

RUN apt-get install -y python3 python3-pip python3-setuptools

ENV JAVA_HOME /usr/lib/jvm/java-11-openjdk-amd64/

RUN curl -O https://dist.apache.org/repos/dist/release/hadoop/common/KEYS

RUN gpg --import KEYS

########## Install Hadoop ##########

ENV HADOOP_VERSION 3.3.6
ENV HADOOP_URL https://downloads.apache.org/hadoop/common/hadoop-$HADOOP_VERSION/hadoop-$HADOOP_VERSION.tar.gz

RUN set -x \
    && curl -fSL "$HADOOP_URL" -o /tmp/hadoop.tar.gz \
    && curl -fSL "$HADOOP_URL.asc" -o /tmp/hadoop.tar.gz.asc \
    && gpg --verify /tmp/hadoop.tar.gz.asc \
    && tar -xzf /tmp/hadoop.tar.gz -C /opt/ \
    && rm /tmp/hadoop.tar.gz*

RUN ln -s /opt/hadoop-$HADOOP_VERSION/etc/hadoop /etc/hadoop

RUN mkdir -p /opt/hadoop-$HADOOP_VERSION/logs 

RUN mkdir -p /hadoop-data

ENV HADOOP_HOME=/opt/hadoop-$HADOOP_VERSION
ENV HADOOP_CONF_DIR=/etc/hadoop
ENV MULTIHOMED_NETWORK=1
ENV USER root

ENV PATH $HADOOP_HOME/bin/:$PATH

######## Install Spark ##########

ENV SPARK_VERSION 3.4.3
ENV SPARK_URL https://downloads.apache.org/spark/spark-$SPARK_VERSION/spark-$SPARK_VERSION-bin-hadoop3.tgz
ENV SPARK_HOME /opt/spark-$SPARK_VERSION-bin-hadoop3
ENV PATH $SPARK_HOME/bin/:$PATH
ENV PYSPARK_PYTHON python3
ENV PYTHONHASHSEED=1

RUN set -x \
    && curl -fSL "$SPARK_URL" -o /tmp/spark.tgz \
    && tar -xvzf /tmp/spark.tgz -C /opt/ \
    && rm /tmp/spark.tgz*

# Copy configuration files
COPY ../base/conf/core-site.xml $HADOOP_CONF_DIR/core-site.xml
COPY ../base/conf/hdfs-site.xml $HADOOP_CONF_DIR/hdfs-site.xml
COPY ../base/conf/mapred-site.xml $HADOOP_CONF_DIR/mapred-site.xml
COPY ../base/conf/yarn-site.xml $HADOOP_CONF_DIR/yarn-site.xml

# Copy Spark configuration
COPY ../base/conf/core-site.xml ${SPARK_HOME}/conf
COPY ../base/conf/yarn-site.xml ${SPARK_HOME}/conf
COPY ../base/conf/spark-defaults.conf ${SPARK_HOME}/conf
COPY ../base/conf/spark-env.sh ${SPARK_HOME}/conf
RUN chmod +x ${SPARK_HOME}/conf/spark-env.sh

# Create necessary directories
RUN mkdir -p /hadoop/dfs/name
RUN mkdir -p /hadoop/dfs/data
RUN mkdir -p /tmp/hadoop-yarn/local
RUN mkdir -p /tmp/hadoop-yarn/logs

# Copy entrypoint script
COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

ENTRYPOINT ["/entrypoint.sh"]

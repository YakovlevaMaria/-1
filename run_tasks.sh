#!/bin/bash

HDFS_URI="hdfs://192.168.34.2:8020"
YARN_HOST="192.168.34.2"
YARN_PORT=8032

echo "=== 1. Создание директории /creatme ==="
hdfs dfs -D fs.defaultFS=$HDFS_URI -mkdir -p /creatme

echo "=== 2. Удаление директории /delme ==="
hdfs dfs -D fs.defaultFS=$HDFS_URI -rm -r -f /delme

echo "=== 3. Создание файла /nonnull.txt ==="
echo "Some random content for testing purposes." | hdfs dfs -D fs.defaultFS=$HDFS_URI -put -f - /nonnull.txt

echo "=== 4. Wordcount для /shadow.txt ==="
hdfs dfs -D fs.defaultFS=$HDFS_URI -test -e /shadow.txt
if [ $? -ne 0 ]; then
    echo "Ошибка: /shadow.txt не найден в HDFS"
    exit 1
fi

hadoop jar $HADOOP_HOME/share/hadoop/mapreduce/hadoop-mapreduce-examples-*.jar wordcount \
    -D fs.defaultFS=$HDFS_URI \
    -D mapreduce.framework.name=yarn \
    -D yarn.resourcemanager.address=$YARN_HOST:$YARN_PORT \
    /shadow.txt /wordcount_output

echo "=== 5. Запись числа вхождений 'Innsmouth' ==="
COUNT=$(hdfs dfs -D fs.defaultFS=$HDFS_URI -cat /wordcount_output/part-r-00000 2>/dev/null | grep -w "Innsmouth" | awk '{print $2}')

if [ -z "$COUNT" ]; then
    COUNT=0
fi

echo $COUNT | hdfs dfs -D fs.defaultFS=$HDFS_URI -put -f - /whataboutinsmouth.txt

echo "=== Готово ==="
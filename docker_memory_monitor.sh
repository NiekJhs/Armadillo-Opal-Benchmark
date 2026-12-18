#!/bin/bash

# config
OUTPUT="./results/docker_memory_usage.csv"
INTERVAL=5  

if [ ! -f "$OUTPUT" ]; then
    echo "timestamp,container_id,container_name,memory_usage,memory_limit,memory_percentage" > "$OUTPUT"
fi

echo "Docker container memory usage..."
echo "Writing measurements to $OUTPUT"
echo "Press CTRL+C to stop."

while true; do
    TIMESTAMP=$(date '+%Y-%m-%d %H:%M:%S')

    # Get memory statistics for running containers
    docker stats --no-stream --format \
        "{{.ID}},{{.Name}},{{.MemUsage}},{{.MemPerc}}" |
    while IFS=',' read -r ID NAME MEM_USAGE MEM_PERCENTAGE; do

        # Separate memory usage and memory limit
        USAGE=$(echo "$MEM_USAGE" | awk '{print $1}')
        LIMIT=$(echo "$MEM_USAGE" | awk '{print $3}')

        echo "$TIMESTAMP,$ID,$NAME,$USAGE,$LIMIT,$MEM_PERCENTAGE" >> "$OUTPUT"
    done

    sleep "$INTERVAL"
done

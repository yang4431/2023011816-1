#!/bin/bash

# 1. Check arguments
if [ $# -ne 2 ]; then
    echo "Usage: $0 [target_directory] [days]"
    exit 1
fi

TARGET_DIR=$1
DAYS=$2
TIMESTAMP=$(date +%Y%m%d_%H%M%S)
BACKUP_FILE="backup_$TIMESTAMP.tar.gz"

# 2. Check if the target directory exists
if [ ! -d "$TARGET_DIR" ]; then
    echo "Error: Directory $TARGET_DIR does not exist."
    exit 1
fi

echo "Starting backup: Compressing files older than $DAYS days into $BACKUP_FILE"

# 3. Find and compress old files
# Files found by find are passed to tar for compression
find "$TARGET_DIR" -type f -mtime +"$DAYS" | tar -cvzf "$TARGET_DIR/$BACKUP_FILE" -T -

# 4. Check success and delete original files
if [ $? -eq 0 ]; then
    echo "Backup and compression completed successfully."
    
    # Delete original old files except for the newly created backup file
    find "$TARGET_DIR" -type f -mtime +"$DAYS" ! -name "backup_*.tar.gz" -delete
    echo "Old original files have been deleted."
else
    echo "Error occurred during backup."
    exit 1
fi

echo "All tasks completed successfully."

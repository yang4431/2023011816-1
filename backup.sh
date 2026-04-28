#!/bin/bash

# --- Set the Backup Directory ---
# This is where the compressed backup files will be stored
BACKUP_DIR="$HOME/backup_archive"

# 1. Handle User Input Arguments (Set default values if omitted)
# Target directory: If $1 is missing, use current directory (.)
TARGET_DIR=${1:-.}
# Days: If $2 is missing, use 30 days as default
DAYS=${2:-30}

TIMESTAMP=$(date +%Y%m%d_%H%M%S)
BACKUP_FILE="backup_$TIMESTAMP.tar.gz"

# 2. Create the backup directory if it doesn't exist
if [ ! -d "$BACKUP_DIR" ]; then
    mkdir -p "$BACKUP_DIR"
fi

# 3. Check if the target directory exists
if [ ! -d "$TARGET_DIR" ]; then
    echo "Error: Directory $TARGET_DIR does not exist."
    exit 1
fi

echo "Starting backup from [$TARGET_DIR] for files older than [$DAYS] days."
echo "Backup destination: $BACKUP_DIR/$BACKUP_FILE"

# 4. Find old files, compress them, and move to the backup directory
# Using -print0 and --null to handle filenames with spaces safely
find "$TARGET_DIR" -type f -mtime +"$DAYS" -print0 | tar --null -cvzf "$BACKUP_DIR/$BACKUP_FILE" -T - 2>/dev/null

# 5. Check if compression was successful, then delete original files
if [ $? -eq 0 ]; then
    echo "Backup and compression completed successfully."
    
    # Delete the original old files
    find "$TARGET_DIR" -type f -mtime +"$DAYS" -delete
    echo "Original files older than $DAYS days have been deleted."
else
    echo "Error: Backup failed. Original files were not deleted."
    exit 1
fi

echo "All tasks completed successfully."

#!/bin/bash

# Variables
BUCKET_NAME="qa-ddp-ue1-536697244346-lambda-bucket"
REGION="us-east-1"  # Change this to your AWS region

# Python file and folder names
declare -a PYTHON_FILES=("create-dataset.py" "create-dashboard.py" "refresh-config.py" "etl-config.py")
declare -a FOLDERS=("create-dataset" "create-dashboard" "refresh-config" "etl-config")
declare -a ZIP_FILES=("create-dataset.zip" "create-dashboard.zip" "refresh-config.zip" "etl-config.zip")

# Check if bucket exists
if aws s3 ls "s3://$BUCKET_NAME" 2>&1 | grep -q 'NoSuchBucket'; then
    echo "Bucket does not exist. Creating..."
    aws s3 mb "s3://$BUCKET_NAME" --region $REGION
else
    echo "Bucket already exists."
fi

# Create directories in S3
echo "Creating directories in S3..."
for folder in "${FOLDERS[@]}"; do
    aws s3api put-object --bucket "$BUCKET_NAME" --key "$folder/"
done

# Zip and upload Python files
for i in "${!PYTHON_FILES[@]}"; do
    PY_FILE="${PYTHON_FILES[$i]}"
    ZIP_FILE="${ZIP_FILES[$i]}"
    FOLDER="${FOLDERS[$i]}"
    
    if [ -f "$PY_FILE" ]; then
        echo "Zipping $PY_FILE..."
        zip "$ZIP_FILE" "$PY_FILE"
        echo "Uploading $ZIP_FILE to s3://$BUCKET_NAME/$FOLDER/..."
        aws s3 cp "$ZIP_FILE" "s3://$BUCKET_NAME/$FOLDER/"
    else
        echo "File $PY_FILE not found!"
    fi
done

echo "Script execution completed."

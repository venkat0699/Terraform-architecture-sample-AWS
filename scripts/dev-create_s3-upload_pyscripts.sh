#!/bin/bash

# Variables
BUCKET_NAME="dev-ddp-ue1-536697244346-lambda-bucket"
REGION="us-east-1"  # Change this to your AWS region
PYTHON_FILE_1="create-dataset.py"
PYTHON_FILE_2="create-dashboard.py"
FOLDER_1="create-dataset"
FOLDER_2="create-dashboard"
ZIP_FILE_1="create-dataset.zip"
ZIP_FILE_2="create-dashboard.zip"

# Check if bucket exists
if aws s3 ls "s3://$BUCKET_NAME" 2>&1 | grep -q 'NoSuchBucket'; then
    echo "Bucket does not exist. Creating..."
    aws s3 mb "s3://$BUCKET_NAME" --region $REGION
else
    echo "Bucket already exists."
fi

# Create directories in S3
echo "Creating directories in S3..."
aws s3api put-object --bucket "$BUCKET_NAME" --key "$FOLDER_1/"
aws s3api put-object --bucket "$BUCKET_NAME" --key "$FOLDER_2/"

# Zip and upload Python files
if [ -f "$PYTHON_FILE_1" ] && [ -f "$PYTHON_FILE_2" ]; then
    echo "Zipping Python files..."
    zip "$ZIP_FILE_1" "$PYTHON_FILE_1"
    zip "$ZIP_FILE_2" "$PYTHON_FILE_2"
    echo "Uploading $ZIP_FILE_1 to S3..."
    aws s3 cp "$ZIP_FILE_1" "s3://$BUCKET_NAME/$FOLDER_1/"
    echo "Uploading $ZIP_FILE_2 to S3..."
    aws s3 cp "$ZIP_FILE_2" "s3://$BUCKET_NAME/$FOLDER_2/"
else
    echo "One or both Python files not found!"
fi

echo "Script execution completed."

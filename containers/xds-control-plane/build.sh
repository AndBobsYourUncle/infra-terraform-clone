#!/bin/bash

set -e

# Configuration
REGION="us-east-1"
ACCOUNT_ID="${ACCOUNT_ID:?Error: ACCOUNT_ID environment variable is required}"
REPO_NAME="xds-control-plane"
IMAGE_TAG="latest"

# ECR repository URL
ECR_REPO="${ACCOUNT_ID}.dkr.ecr.${REGION}.amazonaws.com/${REPO_NAME}"

echo "Building xDS Control Plane container..."

# Build the container
docker build -t ${REPO_NAME}:${IMAGE_TAG} .

# Tag for ECR
docker tag ${REPO_NAME}:${IMAGE_TAG} ${ECR_REPO}:${IMAGE_TAG}

# Get ECR login token and login
aws ecr get-login-password --region ${REGION} | docker login --username AWS --password-stdin ${ECR_REPO}

# Push to ECR
echo "Pushing to ECR..."
docker push ${ECR_REPO}:${IMAGE_TAG}

echo "Successfully built and pushed ${ECR_REPO}:${IMAGE_TAG}"
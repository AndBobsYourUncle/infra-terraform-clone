#!/bin/bash
set -e

# Configuration
REGION="us-east-1"
ACCOUNT_ID="${ACCOUNT_ID:?Error: ACCOUNT_ID environment variable is required}"
IMAGE_NAME="envoy-ingress"
TAG="${1:-latest}"

# Build image
echo "Building Envoy ingress proxy image..."
docker build -t ${IMAGE_NAME}:${TAG} .

# Tag for ECR
ECR_URI="${ACCOUNT_ID}.dkr.ecr.${REGION}.amazonaws.com/${IMAGE_NAME}"
docker tag ${IMAGE_NAME}:${TAG} ${ECR_URI}:${TAG}

# Push to ECR
echo "Pushing to ECR..."
aws ecr get-login-password --region ${REGION} | docker login --username AWS --password-stdin ${ECR_URI}
docker push ${ECR_URI}:${TAG}

# Success
echo "✅ Image pushed to ${ECR_URI}:${TAG}"
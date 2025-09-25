#!/bin/bash

# Docker Build and Push Script for myapp_v3
# Usage: ./build-and-push.sh [your-dockerhub-username]

set -e  # Exit on any error

# Configuration
IMAGE_NAME="myapp_v3"
DOCKERHUB_USERNAME=${1:-"yourusername"}  # Use provided username or default

echo "🏗️  Building Docker image..."
echo "Image name: ${IMAGE_NAME}"
echo "Docker Hub username: ${DOCKERHUB_USERNAME}"
echo ""

# Navigate to project directory
cd "$(dirname "$0")"

# Build the Maven project
echo "📦 Building Maven project..."
mvn clean package -DskipTests
echo "✅ Maven build completed"
echo ""

# Build Docker image
echo "🐳 Building Docker image..."
docker build -t ${IMAGE_NAME} .
docker tag ${IMAGE_NAME} ${DOCKERHUB_USERNAME}/${IMAGE_NAME}
echo "✅ Docker image built and tagged"
echo ""

# Optional: Run container locally for testing
echo "🧪 Testing container locally..."
echo "Starting container on port 8080..."
CONTAINER_ID=$(docker run -d -p 8080:8080 ${DOCKERHUB_USERNAME}/${IMAGE_NAME})
echo "Container started with ID: ${CONTAINER_ID}"
echo "Waiting 10 seconds for application to start..."
sleep 10

# Test endpoints
echo "Testing endpoints..."
if curl -s http://localhost:8080/mapping1 > /dev/null; then
    echo "✅ Application is running correctly"
    echo "📍 Test endpoints:"
    echo "   - http://localhost:8080/mapping1"
    echo "   - http://localhost:8080/mapping2"  
    echo "   - http://localhost:8080/mapping3"
    echo "   - http://localhost:8080/mapping4"
else
    echo "❌ Application test failed"
fi

# Stop test container
echo "Stopping test container..."
docker stop ${CONTAINER_ID}
docker rm ${CONTAINER_ID}
echo ""

# Push to Docker Hub
echo "🚀 Pushing to Docker Hub..."
echo "Make sure you're logged in to Docker Hub (docker login)"
read -p "Press Enter to continue with push or Ctrl+C to cancel..."

docker push ${DOCKERHUB_USERNAME}/${IMAGE_NAME}
echo "✅ Successfully pushed to Docker Hub: ${DOCKERHUB_USERNAME}/${IMAGE_NAME}"
echo ""

echo "🎉 Build and push completed successfully!"
echo "You can now run your image anywhere with:"
echo "docker run -p 8080:8080 ${DOCKERHUB_USERNAME}/${IMAGE_NAME}"
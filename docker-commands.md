# Docker Commands for myapp_v3

## Prerequisites
1. Make sure Docker Desktop is running
2. Make sure you're logged into Docker Hub (`docker login`)
3. Make sure your application JAR file is built (`mvn clean package`)

## Build Docker Image
```bash
# Navigate to the project directory (where Dockerfile is located)
cd T:\M15\MyApp\myapp\myapp

# Build the Docker image with tag myapp_v3
docker build -t myapp_v3 .

# Optional: Build with your Docker Hub username (replace 'yourusername' with your actual Docker Hub username)
docker build -t yourusername/myapp_v3 .
```

## Run Docker Container Locally (for testing)
```bash
# Run the container on port 8080
docker run -p 8080:8080 myapp_v3

# Run in detached mode (background)
docker run -d -p 8080:8080 myapp_v3
```

## Push to Docker Hub
```bash
# First, tag your image with your Docker Hub username (replace 'yourusername' with your actual Docker Hub username)
docker tag myapp_v3 yourusername/myapp_v3

# Push to Docker Hub
docker push yourusername/myapp_v3
```

## Alternative: Build and Tag in One Command
```bash
# Build and tag with Docker Hub username directly (replace 'yourusername' with your actual Docker Hub username)
docker build -t yourusername/myapp_v3 .

# Then push
docker push yourusername/myapp_v3
```

## Verify Your Image
```bash
# List local Docker images
docker images

# Check if your image is running
docker ps
```

## Test the Deployed Application
Once the container is running, test your endpoints:
- http://localhost:8080/mapping1
- http://localhost:8080/mapping2
- http://localhost:8080/mapping3
- http://localhost:8080/mapping4
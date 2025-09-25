#!/bin/bash

# Package Source Code for OpenShift Internal Deployment
# This script creates a clean source package without external dependencies

echo "📦 Packaging source code for OpenShift internal deployment..."

# Create clean source directory
rm -rf myapp-internal-source
mkdir -p myapp-internal-source/src/main/java/com/example/myapp
mkdir -p myapp-internal-source/src/main/resources
mkdir -p myapp-internal-source/src/test/java/com/example/myapp

echo "📁 Copying source files..."

# Copy Java source files
cp src/main/java/com/example/myapp/*.java myapp-internal-source/src/main/java/com/example/myapp/
echo "✅ Copied Java source files"

# Copy resources
cp src/main/resources/* myapp-internal-source/src/main/resources/ 2>/dev/null || echo "ℹ️  No additional resources to copy"
echo "✅ Copied application.properties"

# Copy test files if they exist
cp src/test/java/com/example/myapp/*.java myapp-internal-source/src/test/java/com/example/myapp/ 2>/dev/null || echo "ℹ️  No test files to copy"

# Copy Maven POM
cp pom.xml myapp-internal-source/
echo "✅ Copied pom.xml"

# Create .s2i directory for OpenShift Source-to-Image
mkdir -p myapp-internal-source/.s2i

# Create S2I environment file
cat > myapp-internal-source/.s2i/environment << EOF
MAVEN_ARGS=clean package -DskipTests
MAVEN_ARGS_APPEND=-Dspring.profiles.active=openshift
ARTIFACT_DIR=target
EOF

echo "✅ Created S2I configuration"

# Create README for the package
cat > myapp-internal-source/README.md << EOF
# MyApp Internal Source Package

This package contains the complete source code for the MyApp Spring Boot application.

## Contents:
- Spring Boot 3.5.6 application
- 4 REST API endpoints (/mapping1-4)
- Prometheus metrics integration
- Health checks configured

## Build Requirements:
- OpenJDK 17
- Maven 3.6+

## Endpoints:
- GET /mapping1 - Returns "This is mapping1 API endpoint being called!"
- GET /mapping2 - Returns "This is mapping2 API endpoint being called!"
- GET /mapping3 - Returns "This is mapping3 API endpoint being called!"
- GET /mapping4 - Returns "This is mapping4 API endpoint being called!"
- GET /actuator/health - Application health check
- GET /actuator/prometheus - Prometheus metrics

## Deployment:
This package is designed for OpenShift Source-to-Image (S2I) deployment.
EOF

echo "✅ Created documentation"

# Create ZIP package
cd myapp-internal-source
zip -r ../myapp-internal-source.zip . -x "*.git*" "target/*" "*.DS_Store"
cd ..

echo "✅ Created ZIP package: myapp-internal-source.zip"

# Show package contents
echo ""
echo "📋 Package contents:"
unzip -l myapp-internal-source.zip

echo ""
echo "🎯 Package ready for OpenShift deployment!"
echo ""
echo "📤 Upload methods:"
echo "1. Web Console: + (Add) → From Git → Upload ZIP/TAR → Select myapp-internal-source.zip"
echo "2. Web Console: + (Add) → Import from Git → Upload this ZIP file"
echo "3. CLI: oc new-app --name=myapp-internal --code=myapp-internal-source.zip"
echo ""
echo "🚀 After upload, OpenShift will:"
echo "   - Extract source code"
echo "   - Detect Maven project"
echo "   - Build using OpenJDK 17"
echo "   - Create internal container image"
echo "   - Deploy application"
echo "   - Create route for external access"
echo ""
echo "✅ No external Docker registry required!"

# Clean up temporary directory
rm -rf myapp-internal-source

echo "🎉 Source package ready: myapp-internal-source.zip"
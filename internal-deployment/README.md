# OpenShift Internal Deployment - No External Dependencies

## Method 1: Upload Source Code via Web Console (Easiest)

### Step 1: Create a ZIP file with your source code

In your current directory, create a ZIP with the essential files:

```bash
# Create a clean source package
mkdir -p myapp-source/src/main/java/com/example/myapp
mkdir -p myapp-source/src/main/resources

# Copy the essential files
cp src/main/java/com/example/myapp/*.java myapp-source/src/main/java/com/example/myapp/
cp src/main/resources/application.properties myapp-source/src/main/resources/
cp pom.xml myapp-source/

# Create the ZIP
cd myapp-source
zip -r ../myapp-source.zip .
```

### Step 2: Deploy via OpenShift Web Console

1. **Go to "+" (Add) → "From Git"**
2. **BUT instead of Git URL, click "Upload ZIP/TAR"**
3. **Upload your `myapp-source.zip` file**
4. **Configure:**
   - **Builder Image**: Java (OpenJDK 17)
   - **Application Name**: myapp-internal
   - **Name**: myapp
   - **Create Route**: ✅ Yes

### Step 3: Let OpenShift Build Everything

OpenShift will:
- Extract your source code
- Detect it's a Maven project
- Build using internal Maven repositories
- Create container image in internal registry
- Deploy your application

## Method 2: Use Built-in JAR Upload

### Step 2A: Build JAR locally
```bash
mvn clean package -DskipTests
```

### Step 2B: Upload JAR to OpenShift

1. **In OpenShift Web Console:**
   - Go to "+" (Add) → "Upload JAR file"
   - Or use "Import YAML" with the s2i-deployment.yaml

2. **Upload your JAR file**: `target/myapp-0.0.1-SNAPSHOT.jar`

3. **Configure deployment:**
   - Base Image: `registry.access.redhat.com/ubi8/openjdk-17`
   - Port: 8080
   - Route: Yes

## Method 3: Complete YAML Deployment (Advanced)

Use the YAML files I created in the `internal-deployment/` folder:

### Via Web Console:
1. **Go to "+" (Add) → "Import YAML"**
2. **Copy and paste the content of `s2i-deployment.yaml`**
3. **Click "Create"**

### Via CLI (if available):
```bash
oc apply -f internal-deployment/s2i-deployment.yaml
```

## Method 4: Create New Project from Template

1. **In Web Console, go to "+" (Add)**
2. **Select "From Catalog"**
3. **Search for "Java" or "Spring Boot"**
4. **Use OpenJDK template**
5. **Configure with your source code**

## Verification Steps

After deployment:

1. **Check Build Status:**
   - Go to "Builds" → "BuildConfigs"
   - Watch the build progress

2. **Check Pod Status:**
   - Go to "Workloads" → "Pods"
   - Ensure pod is "Running"

3. **Test Application:**
   - Get route URL from "Networking" → "Routes"
   - Test: `route-url/mapping1`, `route-url/mapping2`, etc.

## Advantages of Internal Deployment

✅ **No external dependencies**
✅ **Uses OpenShift's internal image registry**
✅ **Builds happen inside OpenShift**
✅ **Automatic security scanning**
✅ **Full control over build process**
✅ **No Docker Hub or external registry needed**

## Files Created for Internal Deployment

- `source-configmap.yaml` - Contains all your source code
- `build-config.yaml` - Build configuration for internal builds
- `s2i-deployment.yaml` - Complete deployment using Source-to-Image

Choose the method that works best for your OpenShift environment!
# OpenShift Internal Deployment Guide
# No External Dependencies - Build Everything Inside OpenShift

## Option 1: Deploy from Git Repository (Recommended)

### Step 1: Create a Git Repository (if you don't have one)

1. Create a repository on GitHub/GitLab/Bitbucket
2. Push your code:
   ```bash
   git init
   git add .
   git commit -m "Initial commit - MyApp with Prometheus"
   git branch -M main
   git remote add origin <your-git-repo-url>
   git push -u origin main
   ```

### Step 2: Deploy from Git in OpenShift Web Console

1. **Go to "+" (Add) → "From Git"**
2. **Fill in the form:**
   - **Git Repo URL**: `your-git-repository-url`
   - **Git Reference**: `main` (or your branch name)
   - **Context Dir**: `myapp/myapp` (path to your Maven project)
   - **Application Name**: `myapp-internal`
   - **Name**: `myapp`
   - **Builder Image**: `Java` (OpenShift will auto-detect)
   - **Builder Image Version**: `openjdk-17-ubi8`

3. **Advanced Options:**
   - **Create Route**: ✅ Check this
   - **Target Port**: `8080`
   - **Build Configuration**:
     - **Environment Variables**:
       - `MAVEN_ARGS`: `clean package -DskipTests`

4. **Click "Create"**

OpenShift will:
- Clone your repository
- Detect it's a Maven/Java project
- Build using OpenJDK 17
- Create the container image internally
- Deploy the application

## Option 2: Upload Source Code Directly

### Step 2A: Binary Build (Upload JAR)

1. **Build your JAR locally first:**
   ```bash
   mvn clean package -DskipTests
   ```

2. **In OpenShift Web Console:**
   - Go to "+" (Add) → "Import YAML"
   - Create a BuildConfig for binary build

3. **Use OpenShift CLI to upload JAR:**
   ```bash
   # Create a binary build
   oc new-build --name=myapp --binary --strategy=docker
   
   # Upload your JAR file
   oc start-build myapp --from-file=target/myapp-0.0.1-SNAPSHOT.jar --follow
   
   # Deploy from the built image
   oc new-app myapp
   oc expose service/myapp
   ```

### Step 2B: Upload Source Code via Web Console

1. **Create a ConfigMap with your source code:**
   - Go to "Workloads" → "ConfigMaps"
   - Create a ConfigMap with your source files

2. **Create BuildConfig that uses the ConfigMap**

## Option 3: Create Everything via YAML (Completely Internal)

Let me create YAML files that build everything internally:
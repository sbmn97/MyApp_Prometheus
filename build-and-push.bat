@echo off
REM Docker Build and Push Script for myapp_v3 (Windows)
REM Usage: build-and-push.bat [your-dockerhub-username]

setlocal enabledelayedexpansion

REM Configuration
set IMAGE_NAME=myapp_v3
if "%1"=="" (
    set DOCKERHUB_USERNAME=yourusername
) else (
    set DOCKERHUB_USERNAME=%1
)

echo 🏗️  Building Docker image...
echo Image name: %IMAGE_NAME%
echo Docker Hub username: %DOCKERHUB_USERNAME%
echo.

REM Navigate to script directory
cd /d "%~dp0"

REM Build the Maven project
echo 📦 Building Maven project...
call mvn clean package -DskipTests
if errorlevel 1 (
    echo ❌ Maven build failed
    pause
    exit /b 1
)
echo ✅ Maven build completed
echo.

REM Build Docker image
echo 🐳 Building Docker image...
docker build -t %IMAGE_NAME% .
if errorlevel 1 (
    echo ❌ Docker build failed
    pause
    exit /b 1
)

docker tag %IMAGE_NAME% %DOCKERHUB_USERNAME%/%IMAGE_NAME%
if errorlevel 1 (
    echo ❌ Docker tag failed
    pause
    exit /b 1
)
echo ✅ Docker image built and tagged
echo.

REM Test container locally
echo 🧪 Testing container locally...
echo Starting container on port 8080...
for /f %%i in ('docker run -d -p 8080:8080 %DOCKERHUB_USERNAME%/%IMAGE_NAME%') do set CONTAINER_ID=%%i
echo Container started with ID: %CONTAINER_ID%
echo Waiting 15 seconds for application to start...
timeout /t 15 /nobreak >nul

REM Test endpoints using PowerShell
echo Testing endpoints...
powershell -command "try { $response = Invoke-WebRequest -Uri 'http://localhost:8080/mapping1' -UseBasicParsing -TimeoutSec 5; if ($response.StatusCode -eq 200) { Write-Host '✅ Application is running correctly' } } catch { Write-Host '❌ Application test failed: ' $_.Exception.Message }"

echo 📍 Test endpoints:
echo    - http://localhost:8080/mapping1
echo    - http://localhost:8080/mapping2
echo    - http://localhost:8080/mapping3
echo    - http://localhost:8080/mapping4
echo.

REM Stop test container
echo Stopping test container...
docker stop %CONTAINER_ID%
docker rm %CONTAINER_ID%
echo.

REM Push to Docker Hub
echo 🚀 Pushing to Docker Hub...
echo Make sure you're logged in to Docker Hub (docker login)
pause

docker push %DOCKERHUB_USERNAME%/%IMAGE_NAME%
if errorlevel 1 (
    echo ❌ Docker push failed
    pause
    exit /b 1
)
echo ✅ Successfully pushed to Docker Hub: %DOCKERHUB_USERNAME%/%IMAGE_NAME%
echo.

echo 🎉 Build and push completed successfully!
echo You can now run your image anywhere with:
echo docker run -p 8080:8080 %DOCKERHUB_USERNAME%/%IMAGE_NAME%
pause
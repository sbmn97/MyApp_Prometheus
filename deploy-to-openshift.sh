#!/bin/bash

# OpenShift Deployment Script for MyApp v3 with Monitoring
# Usage: ./deploy-to-openshift.sh

set -e

echo "🚀 Deploying MyApp v3 to OpenShift with Monitoring Stack..."

# Check if oc is installed
if ! command -v oc &> /dev/null; then
    echo "❌ Error: OpenShift CLI (oc) is not installed or not in PATH"
    echo "Please install from: https://mirror.openshift.com/pub/openshift-v4/clients/oc/latest/"
    exit 1
fi

# Check if logged in to OpenShift
if ! oc whoami &> /dev/null; then
    echo "❌ Error: Not logged in to OpenShift cluster"
    echo "Please run: oc login <your-cluster-url>"
    exit 1
fi

echo "✅ OpenShift CLI is ready"
echo "📋 Current context: $(oc whoami) on $(oc config current-context)"

# Navigate to monitoring directory
if [ ! -d "openshift-monitoring" ]; then
    echo "❌ Error: openshift-monitoring directory not found"
    echo "Please run this script from the project root directory"
    exit 1
fi

cd openshift-monitoring

echo "📁 Deploying from: $(pwd)"

# Deploy RBAC
echo "🔐 Deploying RBAC configuration..."
oc apply -f rbac.yaml
echo "✅ RBAC deployed"

# Deploy Prometheus Configuration
echo "⚙️  Deploying Prometheus configuration..."
oc apply -f prometheus-config.yaml
echo "✅ Prometheus config deployed"

# Deploy Prometheus
echo "📊 Deploying Prometheus server..."
oc apply -f prometheus-deployment.yaml
echo "✅ Prometheus deployed"

# Deploy Grafana DataSources
echo "🔗 Deploying Grafana datasources..."
oc apply -f grafana-datasources.yaml
echo "✅ Grafana datasources deployed"

# Deploy Grafana
echo "📈 Deploying Grafana dashboard..."
oc apply -f grafana-deployment.yaml
echo "✅ Grafana deployed"

# Deploy Application
echo "🎯 Deploying MyApp application..."
oc apply -f myapp-deployment.yaml
echo "✅ MyApp deployed"

echo ""
echo "🎉 Deployment complete! Checking status..."
echo ""

# Wait a moment for pods to start
sleep 5

# Show deployment status
echo "📋 Deployment Status:"
oc get deployments
echo ""

echo "🏃 Pod Status:"
oc get pods
echo ""

echo "🌐 Services:"
oc get services
echo ""

echo "🔗 Routes:"
oc get routes
echo ""

# Get route URL
ROUTE_URL=$(oc get route myapp-route -o jsonpath='{.spec.host}' 2>/dev/null || echo "Route not found")

if [ "$ROUTE_URL" != "Route not found" ]; then
    echo "🎯 Your application is available at:"
    echo "   http://$ROUTE_URL"
    echo ""
    echo "🧪 Test endpoints:"
    echo "   curl http://$ROUTE_URL/mapping1"
    echo "   curl http://$ROUTE_URL/mapping2"  
    echo "   curl http://$ROUTE_URL/mapping3"
    echo "   curl http://$ROUTE_URL/mapping4"
    echo "   curl http://$ROUTE_URL/actuator/health"
    echo "   curl http://$ROUTE_URL/actuator/prometheus"
fi

echo ""
echo "📊 Access Monitoring:"
echo "   Prometheus: oc port-forward service/prometheus-service 9090:9090"
echo "            → http://localhost:9090"
echo "   Grafana:    oc port-forward service/grafana-service 3000:3000" 
echo "            → http://localhost:3000 (admin/admin)"
echo ""

echo "✅ Deployment successful! 🎉"

# Optional: Wait for all pods to be ready
echo "⏳ Waiting for all pods to be ready..."
oc wait --for=condition=available --timeout=300s deployment/prometheus
oc wait --for=condition=available --timeout=300s deployment/grafana  
oc wait --for=condition=available --timeout=300s deployment/myapp

echo "🎯 All services are ready!"
echo ""
echo "🔍 Quick health check:"
if [ "$ROUTE_URL" != "Route not found" ]; then
    echo "Testing health endpoint..."
    if curl -s "http://$ROUTE_URL/actuator/health" > /dev/null; then
        echo "✅ Application health check passed!"
    else
        echo "⚠️  Application might still be starting up"
    fi
fi

echo ""
echo "🚀 Happy monitoring! Your Spring Boot app with Prometheus metrics is now live on OpenShift!"
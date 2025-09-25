# Quick Deployment Guide for OpenShift Web Console

You're at: https://console-openshift-console.apps.rm3.7wse.p1.openshiftapps.com/deploy-image/ns/sbmn97-dev

## Fill in the Deploy Image Form:

### Basic Information:
```
Image name: sbmn97/myapp_v3:prometheus
Application: myapp-monitoring  
Name: myapp
✅ Create a route to the application
```

### Advanced Options → Resource Limits:
```
CPU Request: 100m
CPU Limit: 500m
Memory Request: 256Mi
Memory Limit: 512Mi
```

### Advanced Options → Labels:
```
app=myapp
version=v3
```

### Advanced Options → Ports:
```
Container Port: 8080
Service Port: 8080
Protocol: TCP
```

### Advanced Options → Health Checks:

**Readiness Probe:**
```
Type: HTTP GET
Path: /actuator/health  
Port: 8080
Initial Delay: 15
Period: 5
```

**Liveness Probe:**
```
Type: HTTP GET
Path: /actuator/health
Port: 8080  
Initial Delay: 60
Period: 10
```

## After Deployment:

1. Wait for pod to turn green (Running)
2. Click the route URL arrow icon
3. Test endpoints:
   - Add `/mapping1` to URL
   - Add `/mapping2` to URL  
   - Add `/mapping3` to URL
   - Add `/mapping4` to URL
   - Add `/actuator/health` to URL
   - Add `/actuator/prometheus` to URL

## Expected Results:
- `/mapping1` → "This is mapping1 API endpoint being called!"
- `/mapping2` → "This is mapping2 API endpoint being called!"  
- `/mapping3` → "This is mapping3 API endpoint being called!"
- `/mapping4` → "This is mapping4 API endpoint being called!"
- `/actuator/health` → {"status":"UP"}
- `/actuator/prometheus` → Metrics data

## Troubleshooting:
- If pod doesn't start: Check Events tab
- If route doesn't work: Verify port 8080 is configured
- If health checks fail: Wait longer for startup (Spring Boot takes ~30-60 seconds)

That's it! Your app will be deployed and accessible via the generated route URL.
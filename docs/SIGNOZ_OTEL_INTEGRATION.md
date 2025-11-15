# SigNoz OpenTelemetry Integration Guide

This guide explains how to integrate your applications with SigNoz using OpenTelemetry to collect logs, traces, and metrics.

## Quick Reference

| Service | Protocol | Endpoint | Port |
|---------|----------|----------|------|
| SigNoz UI | HTTP | http://localhost:3301 | 3301 |
| OTEL Collector (gRPC) | gRPC | localhost:4317 | 4317 |
| OTEL Collector (HTTP) | HTTP | http://localhost:4318 | 4318 |

## What is OpenTelemetry?

OpenTelemetry (OTel) is an open-source observability framework that allows you to:
- **Collect Traces**: Track request flows through your application
- **Collect Logs**: Send structured logs from your app
- **Collect Metrics**: Monitor performance indicators

All data is sent to the SigNoz OTEL Collector, which processes and stores it for visualization.

## Endpoint Details

### gRPC Endpoint (4317)
- **Protocol**: gRPC
- **Address**: `localhost:4317` (development)
- **Use Cases**: High-performance applications, microservices
- **SDKs**: All OpenTelemetry SDKs support this

### HTTP Endpoint (4318)
- **Protocol**: JSON over HTTP
- **Address**: `http://localhost:4318` (development)
- **Use Cases**: Language-agnostic, curl/scripting, debugging
- **Supported Paths**:
  - `/v1/traces` - Send trace data (spans)
  - `/v1/logs` - Send log records
  - `/v1/metrics` - Send metric data

## Testing Endpoints

### Test with curl (HTTP)

**Send a test trace:**
```bash
curl -X POST http://localhost:4318/v1/traces \
  -H "Content-Type: application/json" \
  -d '{
    "resourceSpans": [{
      "resource": {
        "attributes": [
          {
            "key": "service.name",
            "value": {"stringValue": "test-service"}
          }
        ]
      },
      "scopeSpans": [{
        "scope": {"name": "test-scope"},
        "spans": [{
          "traceId": "0af7651916cd43dd8448eb211c80319c",
          "spanId": "b7ad6b7169203331",
          "name": "test-span",
          "kind": 1,
          "startTimeUnixNano": "1672531200000000000",
          "endTimeUnixNano": "1672531201000000000",
          "status": {"code": 0}
        }]
      }]
    }]
  }'
```

**Send test logs:**
```bash
curl -X POST http://localhost:4318/v1/logs \
  -H "Content-Type: application/json" \
  -d '{
    "resourceLogs": [{
      "resource": {
        "attributes": [
          {
            "key": "service.name",
            "value": {"stringValue": "test-service"}
          }
        ]
      },
      "scopeLogs": [{
        "scope": {"name": "test-logger"},
        "logRecords": [{
          "timeUnixNano": "1672531200000000000",
          "severityNumber": 2,
          "body": {"stringValue": "Test log message"},
          "attributes": [
            {
              "key": "log.level",
              "value": {"stringValue": "INFO"}
            }
          ]
        }]
      }]
    }]
  }'
```

## Node.js Integration

### Using OpenTelemetry SDK

Install dependencies:
```bash
npm install \
  @opentelemetry/api \
  @opentelemetry/sdk-node \
  @opentelemetry/auto \
  @opentelemetry/exporter-trace-otlp-http \
  @opentelemetry/exporter-logs-otlp-http \
  @opentelemetry/sdk-logs \
  @opentelemetry/resources
```

**Basic Setup (app.js):**
```javascript
const { NodeSDK } = require('@opentelemetry/sdk-node');
const { getNodeAutoInstrumentations } = require('@opentelemetry/auto-instrumentations-node');
const { OTLPTraceExporter } = require('@opentelemetry/exporter-trace-otlp-http');
const { OTLPLogExporter } = require('@opentelemetry/exporter-logs-otlp-http');
const { LoggerProvider, SimpleLogRecordProcessor } = require('@opentelemetry/sdk-logs');

// Configure trace exporter
const traceExporter = new OTLPTraceExporter({
  url: 'http://localhost:4318/v1/traces',
});

// Configure log exporter
const logExporter = new OTLPLogExporter({
  url: 'http://localhost:4318/v1/logs',
});

// Create logger provider
const loggerProvider = new LoggerProvider();
loggerProvider.addLogRecordProcessor(
  new SimpleLogRecordProcessor(logExporter)
);

// Initialize SDK
const sdk = new NodeSDK({
  traceExporter,
  loggerProvider,
  instrumentations: [getNodeAutoInstrumentations()],
  serviceVersion: '1.0.0',
});

sdk.start();

// Application code follows...
```

**Manual Tracing in Express:**
```javascript
const express = require('express');
const { trace } = require('@opentelemetry/api');

const app = express();
const tracer = trace.getTracer('express-app');

app.get('/api/users/:id', async (req, res) => {
  const span = tracer.startSpan('fetch-user', {
    attributes: { 'user.id': req.params.id }
  });

  try {
    // Your logic here
    const user = await fetchUser(req.params.id);
    span.end();
    res.json(user);
  } catch (error) {
    span.recordException(error);
    span.end();
    res.status(500).json({ error: error.message });
  }
});
```

**Manual Logging:**
```javascript
const { logs } = require('@opentelemetry/api');

const logger = logs.getLogger('app-logger');

app.post('/api/data', (req, res) => {
  logger.emit({
    body: `Received data from ${req.ip}`,
    severity_number: 2, // INFO
    attributes: {
      'http.method': req.method,
      'http.path': req.path,
    }
  });

  // Your logic...
  res.json({ status: 'ok' });
});
```

### Using winston + OpenTelemetry Transport

Install:
```bash
npm install winston @opentelemetry/sdk-logs @opentelemetry/exporter-logs-otlp-http
```

**Configuration:**
```javascript
const winston = require('winston');
const { OTLPLogExporter } = require('@opentelemetry/exporter-logs-otlp-http');
const { LoggerProvider, SimpleLogRecordProcessor } = require('@opentelemetry/sdk-logs');

// Setup OTel logger
const logExporter = new OTLPLogExporter({
  url: 'http://localhost:4318/v1/logs',
});

const loggerProvider = new LoggerProvider();
loggerProvider.addLogRecordProcessor(
  new SimpleLogRecordProcessor(logExporter)
);

// Setup Winston with console + OTel
const logger = winston.createLogger({
  level: 'info',
  format: winston.format.json(),
  transports: [
    new winston.transports.Console(),
    // Add custom OTEL transport here if needed
  ],
});

module.exports = logger;
```

## Python Integration

### Using OpenTelemetry SDK

Install:
```bash
pip install \
  opentelemetry-api \
  opentelemetry-sdk \
  opentelemetry-exporter-otlp-proto-http \
  opentelemetry-instrumentation \
  opentelemetry-instrumentation-requests \
  opentelemetry-instrumentation-flask
```

**Basic Setup (app.py):**
```python
from opentelemetry import trace, logs
from opentelemetry.exporter.otlp.proto.http.trace_exporter import OTLPSpanExporter
from opentelemetry.exporter.otlp.proto.http.log_exporter import OTLPLogExporter
from opentelemetry.sdk.trace import TracerProvider
from opentelemetry.sdk.trace.export import SimpleSpanProcessor
from opentelemetry.sdk.logs import LoggerProvider
from opentelemetry.sdk.logs.export import SimpleLogRecordProcessor
from opentelemetry.instrumentation.requests import RequestsInstrumentor
from opentelemetry.instrumentation.flask import FlaskInstrumentor

# Configure trace exporter
trace_exporter = OTLPSpanExporter(
    endpoint="http://localhost:4318/v1/traces",
)

# Configure log exporter
log_exporter = OTLPLogExporter(
    endpoint="http://localhost:4318/v1/logs",
)

# Setup trace provider
trace_provider = TracerProvider()
trace_provider.add_span_processor(SimpleSpanProcessor(trace_exporter))
trace.set_tracer_provider(trace_provider)

# Setup log provider
logger_provider = LoggerProvider()
logger_provider.add_log_record_processor(
    SimpleLogRecordProcessor(log_exporter)
)
logs.set_logger_provider(logger_provider)

# Auto-instrument libraries
RequestsInstrumentor().instrument()
FlaskInstrumentor().instrument_app(app)

tracer = trace.get_tracer(__name__)

# Application code follows...
```

**Manual Tracing in Flask:**
```python
from flask import Flask, jsonify
from opentelemetry import trace

app = Flask(__name__)
tracer = trace.get_tracer(__name__)

@app.route('/api/users/<user_id>')
def get_user(user_id):
    with tracer.start_as_current_span('fetch-user') as span:
        span.set_attribute('user.id', user_id)
        try:
            user = fetch_user(user_id)
            return jsonify(user)
        except Exception as e:
            span.record_exception(e)
            return jsonify({'error': str(e)}), 500
```

**Manual Logging:**
```python
from opentelemetry import logs

logger_provider = logs.get_logger_provider()
logger = logger_provider.get_logger(__name__)

@app.route('/api/data', methods=['POST'])
def post_data():
    logger.emit({
        'body': f'Received data from {request.remote_addr}',
        'severity_number': 2,  # INFO
        'attributes': {
            'http.method': request.method,
            'http.path': request.path,
        }
    })
    return jsonify({'status': 'ok'})
```

## Java Integration

### Using OpenTelemetry SDK

Add Maven dependencies:
```xml
<dependency>
    <groupId>io.opentelemetry</groupId>
    <artifactId>opentelemetry-api</artifactId>
    <version>1.25.0</version>
</dependency>
<dependency>
    <groupId>io.opentelemetry</groupId>
    <artifactId>opentelemetry-sdk</artifactId>
    <version>1.25.0</version>
</dependency>
<dependency>
    <groupId>io.opentelemetry</groupId>
    <artifactId>opentelemetry-exporter-otlp</artifactId>
    <version>1.25.0</version>
</dependency>
```

**Basic Setup:**
```java
import io.opentelemetry.exporter.otlp.trace.OtlpGrpcSpanExporter;
import io.opentelemetry.sdk.trace.SdkTracerProvider;
import io.opentelemetry.sdk.trace.export.SimpleSpanProcessor;
import io.opentelemetry.api.trace.Tracer;

public class AppInitializer {
    public static Tracer initializeTracing() {
        // Create OTLP exporter (gRPC)
        OtlpGrpcSpanExporter spanExporter = OtlpGrpcSpanExporter.builder()
            .setEndpoint("http://localhost:4317")
            .build();

        // Create tracer provider
        SdkTracerProvider tracerProvider = SdkTracerProvider.builder()
            .addSpanProcessor(new SimpleSpanProcessor(spanExporter))
            .build();

        // Get tracer
        return tracerProvider.get("app-name");
    }
}
```

**Manual Tracing:**
```java
Tracer tracer = initializeTracing();

public User getUser(String userId) {
    Span span = tracer.spanBuilder("fetch-user")
        .setAttribute("user.id", userId)
        .startSpan();

    try (Scope scope = span.makeCurrent()) {
        User user = fetchUserFromDb(userId);
        return user;
    } catch (Exception e) {
        span.recordException(e);
        throw e;
    } finally {
        span.end();
    }
}
```

## Go Integration

### Using OpenTelemetry SDK

Install:
```bash
go get go.opentelemetry.io/otel
go get go.opentelemetry.io/otel/exporters/otlp/otlptrace/otlptracehttp
go get go.opentelemetry.io/otel/sdk/trace
go get go.opentelemetry.io/otel/instrumentation/net/http/otelhttp
```

**Basic Setup (main.go):**
```go
package main

import (
    "context"
    "go.opentelemetry.io/otel"
    "go.opentelemetry.io/otel/exporters/otlp/otlptrace/otlptracehttp"
    "go.opentelemetry.io/otel/sdk/resource"
    "go.opentelemetry.io/otel/sdk/trace"
    semconv "go.opentelemetry.io/otel/semconv/v1.12.0"
)

func initTracer() (*trace.TracerProvider, error) {
    ctx := context.Background()

    // Create OTLP exporter
    exporter, err := otlptracehttp.New(ctx,
        otlptracehttp.WithEndpoint("localhost:4318"),
    )
    if err != nil {
        return nil, err
    }

    // Create resource
    res, err := resource.New(ctx,
        resource.WithAttributes(
            semconv.ServiceNameKey.String("go-app"),
        ),
    )
    if err != nil {
        return nil, err
    }

    // Create tracer provider
    tp := trace.NewTracerProvider(
        trace.WithBatcher(exporter),
        trace.WithResource(res),
    )

    otel.SetTracerProvider(tp)
    return tp, nil
}
```

**Manual Tracing:**
```go
tracer := otel.Tracer("main")

func getUser(ctx context.Context, userID string) (*User, error) {
    ctx, span := tracer.Start(ctx, "fetch-user")
    span.SetAttributes(
        attribute.String("user.id", userID),
    )
    defer span.End()

    user, err := fetchUserFromDB(ctx, userID)
    if err != nil {
        span.RecordError(err)
        return nil, err
    }

    return user, nil
}
```

## Viewing Data in SigNoz

1. Open SigNoz UI: http://localhost:3301
2. Navigate to the appropriate section:
   - **Traces**: View distributed traces and span analysis
   - **Logs**: Search and filter logs from all services
   - **Metrics**: Monitor performance metrics

## Common Issues

### Connection Refused
**Error**: `Connection refused on localhost:4318`
- **Cause**: Port-forwards not active
- **Fix**: Run `cd /home/meaow/local-infra && bash scripts/port-forward.sh`

### Wrong Endpoint Format
**Error**: `Invalid request body`
- **Cause**: Malformed JSON or wrong endpoint path
- **Fix**: Ensure using correct paths:
  - `/v1/traces` for spans
  - `/v1/logs` for logs
  - `/v1/metrics` for metrics

### No Data Appearing
**Error**: Endpoint responds but no data in SigNoz
- **Cause**: Resource attributes might be missing or incorrect
- **Fix**: Ensure `service.name` attribute is set in resource data

### Performance Issues
**Cause**: Too many requests overwhelming collector
- **Fix**: Use batch processors to reduce network calls:
  ```python
  trace_provider.add_span_processor(
      BatchSpanProcessor(trace_exporter)
  )
  ```

## Best Practices

1. **Always set service.name**: Identifies your application in SigNoz
2. **Use batch processors**: Reduces network overhead
3. **Sample selectively**: Don't trace 100% of requests in production
4. **Correlate logs and traces**: Use trace ID in logs for correlation
5. **Set meaningful attributes**: Add business context to spans
6. **Use appropriate severity levels**: ERROR, WARN, INFO, DEBUG, TRACE

## References

- [OpenTelemetry Documentation](https://opentelemetry.io/docs/)
- [SigNoz Documentation](https://signoz.io/docs/)
- [OTEL Protocol Specification](https://opentelemetry.io/docs/reference/specification/protocol/)

## Support

For issues or questions:
1. Check `/home/meaow/local-infra/scripts/status.sh` to verify endpoints are healthy
2. Test with curl as shown in Testing section above
3. Review SigNoz logs: `kubectl logs -n local-dev -l app=signoz-otel-collector`

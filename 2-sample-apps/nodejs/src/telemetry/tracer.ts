import { NodeSDK } from '@opentelemetry/sdk-node';
import { getNodeAutoInstrumentations } from '@opentelemetry/auto-instrumentations-node';
import { OTLPTraceExporter } from '@opentelemetry/exporter-trace-otlp-http';
import { OTLPMetricExporter } from '@opentelemetry/exporter-metrics-otlp-http';
import { B3Propagator } from '@opentelemetry/propagator-b3';
import { JaegerPropagator } from '@opentelemetry/propagator-jaeger';
import { CompositePropagator, W3CTraceContextPropagator, W3CBaggagePropagator } from '@opentelemetry/core';
import {
  PeriodicExportingMetricReader,
} from '@opentelemetry/sdk-metrics';
import { config } from '../config/index';

let sdk: NodeSDK;

export function initTracer(): NodeSDK {
  const traceExporter = new OTLPTraceExporter({
    url: config.otelTracesEndpoint || 'http://localhost:4318/v1/traces',
  });

  const metricExporter = new OTLPMetricExporter({
    url: config.otelTracesEndpoint || 'http://localhost:4318/v1/metrics',
  });

  const propagator = new CompositePropagator({
    propagators: [
      new W3CTraceContextPropagator(),
      new W3CBaggagePropagator(),
      new B3Propagator(),
      new JaegerPropagator(),
    ],
  });

  // Inicializar el SDK de Node.js
  sdk = new NodeSDK({
    traceExporter,
    metricReader: new PeriodicExportingMetricReader({
      exporter: metricExporter,
    }),
    textMapPropagator: propagator,
    instrumentations: [
      getNodeAutoInstrumentations({
        '@opentelemetry/instrumentation-fs': {
          enabled: false,
        },
      }),
    ],
    serviceName: config.serviceName || 'nodejs-service',
  });

  // Inicializar el SDK
  sdk.start();

  console.log('OpenTelemetry iniciado exitosamente');

  return sdk;
}

export function getSDK(): NodeSDK {
  return sdk;
}

export default { initTracer, getSDK };
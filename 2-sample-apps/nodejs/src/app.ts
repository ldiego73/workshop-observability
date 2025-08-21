import { config } from './config/index';
import { initTracer } from './telemetry/tracer';
import { createLogger } from './telemetry/logger';
import tracingMiddleware from './middleware/tracing';
import routes from './routes/index';
import Fastify from 'fastify';

initTracer();

const fastify = Fastify({
  logger: createLogger()
});

const port = config.port;

fastify.register(import('@fastify/cors'), {
  origin: true
});
fastify.register(tracingMiddleware);
fastify.register(routes);

fastify.log.info(`Starting ${config.serviceName} with OpenTelemetry`);

const start = async (): Promise<void> => {
  try {
    await fastify.listen({ port, host: '0.0.0.0' });
    fastify.log.info({ port, service: config.serviceName }, 'Server started with OpenTelemetry');
  } catch (err) {
    fastify.log.error(err);
    process.exit(1);
  }
};

start();

process.on('SIGTERM', async () => {
  const { getSDK } = await import('./telemetry/tracer');
  await getSDK().shutdown();
  process.exit(0);
});
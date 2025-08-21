import { FastifyInstance, FastifyPluginOptions } from 'fastify';
import { trace } from '@opentelemetry/api';

export default async function tracingMiddleware(
  fastify: FastifyInstance,
  options: FastifyPluginOptions
): Promise<void> {
  fastify.addHook('onRequest', async (request, reply) => {
    const span = trace.getActiveSpan();
    if (span) {
      const traceId = span.spanContext().traceId;
      request.traceId = traceId;

      // Añadir trace ID a los logs
      request.log = request.log.child({
        traceId: traceId
      });
    }
  });

  // Añadir trace ID a las cabeceras de respuesta
  fastify.addHook('onSend', async (request, reply, payload) => {
    if (request.traceId) {
      reply.header('x-trace-id', request.traceId);
    }
  });
}
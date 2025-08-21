import { FastifyInstance, FastifyPluginOptions } from 'fastify';

export default async function loggingMiddleware(
  fastify: FastifyInstance,
  options: FastifyPluginOptions
): Promise<void> {
  fastify.addHook('onRequest', async (request, reply) => {
    request.log.info({
      method: request.method,
      url: request.url,
      userAgent: request.headers['user-agent'],
      ip: request.ip
    }, 'Request received');
  });

  fastify.addHook('onResponse', async (request, reply) => {
    request.log.info({
      method: request.method,
      url: request.url,
      statusCode: reply.statusCode,
      responseTime: reply.elapsedTime
    }, 'Request completed');
  });
}
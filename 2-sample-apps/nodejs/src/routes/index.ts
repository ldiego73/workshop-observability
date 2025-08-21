import { FastifyInstance, FastifyPluginOptions } from 'fastify';
import { healthController } from '../controllers/health';
import { serviceCallController } from '../controllers/service';
import { databaseController } from '../controllers/database';
import { chainController } from '../controllers/chain';
import { infoController, rootController } from '../controllers/info';

export default async function routes(
  fastify: FastifyInstance,
  options: FastifyPluginOptions
): Promise<void> {
  // Root endpoint
  fastify.get('/', rootController);

  // Health endpoint
  fastify.get('/health', healthController);

  // Service call endpoint
  fastify.get('/call/:service', serviceCallController);

  // Database operation endpoint
  fastify.get('/db/:operation', databaseController);

  // E2E chain endpoint
  fastify.get('/chain', chainController);

  // Info endpoint
  fastify.get('/info', infoController);
}
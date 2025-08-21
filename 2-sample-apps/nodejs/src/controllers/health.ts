import { FastifyRequest, FastifyReply } from 'fastify';
import { HealthResponse } from '../models/responses';
import databaseService from '../services/database';

export async function healthController(
  request: FastifyRequest,
  reply: FastifyReply
): Promise<HealthResponse> {
  request.log.info('Health check requested');
  
  try {
    const dbResult = await databaseService.healthCheck(request.log);
    const response = new HealthResponse(dbResult, request.traceId || 'unknown');
    
    request.log.info({ response }, 'Health check responded');
    return response;
  } catch (error) {
    const errorMessage = error instanceof Error ? error.message : 'Unknown error';
    request.log.error({ error: errorMessage }, 'Health check failed');
    reply.code(500);
    return new HealthResponse(null, request.traceId || 'unknown');
  }
}
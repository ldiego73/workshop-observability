import { FastifyRequest, FastifyReply } from 'fastify';
import { DatabaseResponse } from '../models/responses';
import databaseService from '../services/database';
import { OperationParams } from '../types/fastify';

export async function databaseController(
  request: FastifyRequest<{ Params: OperationParams }>,
  reply: FastifyReply
): Promise<DatabaseResponse> {
  const { operation } = request.params;
  request.log.info({ operation }, 'Database operation requested');
  
  try {
    const result = await databaseService.simulateOperation(
      operation,
      undefined,
      request.log
    );
    
    return new DatabaseResponse(
      'Database operation successful',
      result,
      request.traceId || 'unknown'
    );
  } catch (error) {
    const errorMessage = error instanceof Error ? error.message : 'Unknown error';
    request.log.error({ error: errorMessage }, 'Database operation failed');
    reply.code(500);
    return new DatabaseResponse(
      'Database operation failed',
      null,
      request.traceId || 'unknown',
      errorMessage
    );
  }
}
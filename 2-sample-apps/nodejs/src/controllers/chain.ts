import { FastifyRequest, FastifyReply } from 'fastify';
import { ChainResponse } from '../models/responses';
import databaseService from '../services/database';
import httpService from '../services/http';

export async function chainController(
  request: FastifyRequest,
  reply: FastifyReply
): Promise<ChainResponse> {
  request.log.info('E2E chain requested - calling Python service');

  try {
    const dbResult = await databaseService.chainOperation(request.log);
    const pythonResponse = await httpService.callPythonService(
      request.traceId || 'unknown',
      request.log
    );

    request.log.info('E2E chain completed successfully');

    return new ChainResponse(
      'E2E chain successful',
      dbResult,
      pythonResponse.data,
      request.traceId || 'unknown'
    );
  } catch (error) {
    const errorMessage = error instanceof Error ? error.message : 'Unknown error';
    request.log.error({ error: errorMessage }, 'E2E chain failed');
    reply.code(503);
    return new ChainResponse(
      'E2E chain failed',
      null,
      null,
      request.traceId || 'unknown',
      errorMessage
    );
  }
}
import { FastifyRequest, FastifyReply } from 'fastify';
import { ServiceCallResponse } from '../models/responses';
import httpService from '../services/http';
import { config } from '../config/index';
import { ServiceParams } from '../types/fastify';

export async function serviceCallController(
  request: FastifyRequest<{ Params: ServiceParams }>,
  reply: FastifyReply
): Promise<ServiceCallResponse> {
  const { service } = request.params;
  request.log.info({ target_service: service }, 'Service call requested');

  try {
    const response = await httpService.callService(
      service,
      request.traceId || 'unknown',
      request.log
    );

    return new ServiceCallResponse(
      'Successful call',
      config.serviceName,
      service,
      response.data,
      null,
      request.traceId || 'unknown'
    );
  } catch (error) {
    const errorMessage = error instanceof Error ? error.message : 'Unknown error';
    const isValidationError = errorMessage.includes('Unrecognized service');
    const statusCode = isValidationError ? 400 : 503;

    reply.code(statusCode);
    return new ServiceCallResponse(
      isValidationError ? 'Unrecognized service' : 'Error calling service',
      config.serviceName,
      service,
      null,
      errorMessage,
      request.traceId || 'unknown'
    );
  }
}
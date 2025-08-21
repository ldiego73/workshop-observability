import { FastifyRequest, FastifyReply } from 'fastify';
import { InfoResponse, RootResponse } from '../models/responses';

export async function infoController(
  request: FastifyRequest,
  reply: FastifyReply
): Promise<InfoResponse> {
  request.log.info('Service info requested');
  return new InfoResponse(request.traceId || 'unknown');
}

export async function rootController(
  request: FastifyRequest,
  reply: FastifyReply
): Promise<RootResponse> {
  request.log.info('Root endpoint accessed');
  return new RootResponse(request.traceId || 'unknown');
}
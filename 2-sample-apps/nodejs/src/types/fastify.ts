import { FastifyRequest } from 'fastify';
import { Context } from '@opentelemetry/api';
import { Span } from '@opentelemetry/api';

declare module 'fastify' {
  interface FastifyRequest {
    traceId?: string;
    traceContext?: Context;
    span?: Span;
  }
}

export interface ServiceParams {
  service: string;
}

export interface OperationParams {
  operation: string;
}

export type FastifyRequestWithTrace = FastifyRequest & {
  traceId: string;
};
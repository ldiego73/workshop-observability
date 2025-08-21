import * as opentelemetry from '@opentelemetry/api';
import { config } from '../config/index.js';
import { FastifyBaseLogger } from 'fastify';

interface DatabaseResult {
    id: number;
    operation: string;
    timestamp: string;
    duration: number;
}

class DatabaseService {
    private tracer: opentelemetry.Tracer;

    constructor() {
        this.tracer = opentelemetry.trace.getTracer(config.serviceName);
    }

    async simulateOperation(
        operation: string,
        duration: number = config.dbSimulationDelay,
        logger: FastifyBaseLogger
    ): Promise<DatabaseResult> {
        return this.tracer.startActiveSpan(`db.${operation}`, async (span) => {
            try {
                span.setAttributes({
                    'db.system': 'postgresql',
                    'db.operation': operation,
                    'db.name': 'sample_db',
                    'db.table': 'users'
                });

                logger.info({ operation, duration }, 'Starting database operation');

                // Simulate database delay
                await new Promise(resolve => setTimeout(resolve, duration));

                const result: DatabaseResult = {
                    id: Math.floor(Math.random() * 1000),
                    operation,
                    timestamp: new Date().toISOString(),
                    duration
                };

                span.setStatus({ code: opentelemetry.SpanStatusCode.OK });
                logger.info({ result }, 'Database operation completed');

                return result;
            } catch (error) {
                span.recordException(error as Error);
                span.setStatus({
                    code: opentelemetry.SpanStatusCode.ERROR,
                    message: error instanceof Error ? error.message : 'Unknown error'
                });
                throw error;
            } finally {
                span.end();
            }
        });
    }

    async healthCheck(logger: FastifyBaseLogger): Promise<DatabaseResult> {
        return this.simulateOperation('health_check', 1000, logger);
    }

    async chainOperation(logger: FastifyBaseLogger): Promise<DatabaseResult> {
        return this.simulateOperation('chain_operation', 2000, logger);
    }
}

export default new DatabaseService();
import axios, { AxiosResponse } from 'axios';
import { config } from '../config/index.js';
import { FastifyBaseLogger } from 'fastify';

class HttpService {
    private timeout: number;

    constructor() {
        this.timeout = config.httpTimeout;
    }

    async callService(
        service: string,
        traceId: string,
        logger: FastifyBaseLogger
    ): Promise<AxiosResponse> {
        let targetURL: string;

        switch (service) {
            case 'golang':
                targetURL = `${config.golangServiceURL}/health`;
                break;
            case 'python':
                targetURL = `${config.pythonServiceURL}/health`;
                break;
            default:
                throw new Error(`Unrecognized service: ${service}. Must be 'golang' or 'python'`);
        }

        logger.info({ url: targetURL }, 'Making HTTP call');

        try {
            // La instrumentación de axios automáticamente propaga el contexto
            const response = await axios.get(targetURL, {
                timeout: this.timeout,
                headers: {
                    'x-trace-id': traceId || 'unknown'
                }
            });

            logger.info({
                status_code: response.status,
                target: service
            }, 'HTTP call completed successfully');

            return response;
        } catch (error) {
            const errorMessage = error instanceof Error ? error.message : 'Unknown error';
            logger.error({
                error: errorMessage,
                url: targetURL
            }, 'HTTP call error');
            throw error;
        }
    }

    async callPythonService(
        traceId: string,
        logger: FastifyBaseLogger
    ): Promise<AxiosResponse> {
        const targetURL = `${config.pythonServiceURL}/health`;

        logger.info({ url: targetURL }, 'Making HTTP call to Python service');

        try {
            const response = await axios.get(targetURL, {
                timeout: this.timeout,
                headers: {
                    'x-trace-id': traceId || 'unknown'
                }
            });

            logger.info('HTTP call to Python service completed successfully');
            return response;
        } catch (error) {
            const errorMessage = error instanceof Error ? error.message : 'Unknown error';
            logger.error({
                error: errorMessage,
                url: targetURL
            }, 'HTTP call to Python service failed');
            throw error;
        }
    }
}

export default new HttpService();
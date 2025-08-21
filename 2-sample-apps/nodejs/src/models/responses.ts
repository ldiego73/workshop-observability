import { config } from '../config/index.js';

interface BaseResponseData {
    timestamp?: string;
    service?: string;
    version?: string;
}

class BaseResponse {
    timestamp: string;
    service: string;
    version: string;

    constructor(data: BaseResponseData = {}) {
        this.timestamp = new Date().toISOString();
        this.service = config.serviceName;
        this.version = config.serviceVersion;
        Object.assign(this, data);
    }
}

export class HealthResponse extends BaseResponse {
    status: string;
    database: any;
    traceId: string;

    constructor(database: any, traceId: string) {
        super();
        this.status = 'healthy';
        this.database = database;
        this.traceId = traceId;
    }
}

export class ServiceCallResponse extends BaseResponse {
    message: string;
    caller: string;
    target: string;
    response: any;
    error: string | null;
    traceId: string | null;

    constructor(
        message: string,
        caller: string,
        target: string,
        response: any = null,
        error: string | null = null,
        traceId: string | null = null
    ) {
        super();
        this.message = message;
        this.caller = caller;
        this.target = target;
        this.response = response;
        this.error = error;
        this.traceId = traceId;
    }
}

export class DatabaseResponse extends BaseResponse {
    message: string;
    result: any;
    traceId: string | null;
    error: string | null;

    constructor(
        message: string,
        result: any,
        traceId: string | null = null,
        error: string | null = null
    ) {
        super();
        this.message = message;
        this.result = result;
        this.traceId = traceId;
        this.error = error;
    }
}

export class ChainResponse extends BaseResponse {
    message: string;
    database: any;
    pythonResponse: any;
    traceId: string | null;
    error: string | null;

    constructor(
        message: string,
        database: any,
        pythonResponse: any,
        traceId: string | null = null,
        error: string | null = null
    ) {
        super();
        this.message = message;
        this.database = database;
        this.pythonResponse = pythonResponse;
        this.traceId = traceId;
        this.error = error;
    }
}

export class InfoResponse extends BaseResponse {
    description: string;
    endpoints: string[];
    traceId: string;

    constructor(traceId: string) {
        super();
        this.description = 'Basic Bun service with Fastify framework, OpenTelemetry, health check and inter-service communication';
        this.endpoints = ['/health', '/call/:service', '/db/:operation', '/chain', '/info'];
        this.traceId = traceId;
    }
}

export class RootResponse extends BaseResponse {
    message: string;
    traceId: string;
    endpoints: string[];

    constructor(traceId: string) {
        super();
        this.message = 'Welcome to Bun TypeScript Service';
        this.traceId = traceId;
        this.endpoints = ['/', '/health', '/call/:service', '/db/:operation', '/chain', '/info'];
    }
}
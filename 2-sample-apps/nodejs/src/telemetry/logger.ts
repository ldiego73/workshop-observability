interface LoggerConfig {
  level: string;
  transport: {
    target: string;
    options: {
      translateTime: string;
      ignore: string;
    };
  };
}

export function createLogger(): LoggerConfig {
  return {
    level: 'info',
    transport: {
      target: 'pino-pretty',
      options: {
        translateTime: 'HH:MM:ss Z',
        ignore: 'pid,hostname'
      }
    }
  };
}
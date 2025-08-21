FROM 829108229719.dkr.ecr.us-west-2.amazonaws.com/docker/library/node:22.18-alpine AS builder

RUN npm install -g pnpm

WORKDIR /app

COPY package.json pnpm-lock.yaml* ./
COPY tsconfig.json ./

RUN pnpm install

COPY src/ ./src/

RUN pnpm run build

FROM 829108229719.dkr.ecr.us-west-2.amazonaws.com/docker/library/node:22.18-alpine AS production

RUN npm install -g pnpm

WORKDIR /app

COPY package.json pnpm-lock.yaml* ./

RUN pnpm install --prod

COPY --from=builder /app/dist ./dist

RUN addgroup -g 1001 -S nodejs && \
    adduser -S nodejs -u 1001

RUN chown -R nodejs:nodejs /app
USER nodejs

EXPOSE 3000

CMD ["pnpm", "start"]
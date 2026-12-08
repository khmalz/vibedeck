FROM oven/bun:1

WORKDIR /app

COPY package.json bun.lock ./
RUN bun install --frozen-lockfile

COPY . .
RUN bun run build

ENV PORT=3333
ENV VIBEDECK_DB_PATH=/data/vibedeck.db

VOLUME ["/data"]
EXPOSE 3333

CMD ["bun", "run", "server/index.ts"]

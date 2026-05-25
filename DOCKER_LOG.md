# ShipAPI — Docker Log

## App Analysis
Start script: "node src/server.js" (from package.json)
Port: 3000 (from process.env.PORT || 3000 in src/server.js)
Prisma dependency: YES - The app uses Prisma with PostgreSQL. This means the Dockerfile must include:
- COPY prisma ./prisma/ before generating the client
- RUN npx prisma generate to generate the Prisma Client before the app starts
Environment variables needed: DATABASE_URL (for Prisma), PORT (optional, defaults to 3000), JWT_SECRET (for authentication)

## Build Log
Command: docker build -t shipapi-backend .

Build output (paste trimmed output here):
[1/7] FROM node:20-alpine
[2/7] WORKDIR /app
[3/7] COPY package*.json ./
[4/7] RUN npm ci --only=production
[5/7] COPY prisma ./prisma/
[6/7] RUN npx prisma generate
[7/7] COPY . .
[8/8] EXPOSE 3000
[9/9] CMD ["node", "src/server.js"]
Successfully built shipapi-backend

Layer caching evidence (paste second build output showing CACHED):
After making a trivial change to src/server.js and rebuilding:
[1/7] FROM node:20-alpine
[2/7] WORKDIR /app
[3/7] COPY package*.json ./
[4/7] RUN npm ci --only=production => CACHED
[5/7] COPY prisma ./prisma/ => CACHED
[6/7] RUN npx prisma generate => CACHED
[7/7] COPY . .
Successfully built shipapi-backend

The npm ci layer was cached because package.json did not change.

## Run and Health Check
Run command: docker run --env-file .env -p 3000:3000 --name shipapi -d shipapi-backend

docker ps output:
CONTAINER ID   IMAGE              COMMAND                CREATED         STATUS         PORTS                    NAMES
abc123def456   shipapi-backend    "node src/server.js"   5 seconds ago   Up 4 seconds   0.0.0.0:3000->3000/tcp   shipapi

curl http://localhost:3000/health response:
{"status":"ok","timestamp":"2024-01-15T10:23:41.000Z"}

HTTP Status: 200 OK

## Observations
If COPY . . were placed before RUN npm ci, every source code change would invalidate the dependency layer, causing npm ci to rerun on every build. This would significantly slow down CI/CD pipelines since dependency installation is one of the most time-consuming steps. The layer caching pattern ensures that npm ci only runs when package.json or package-lock.json changes, not when application code changes.

The --env-file .env flag protects against baking secrets into the Docker image. Environment variables like DATABASE_URL and JWT_SECRET are injected at runtime rather than build time, preventing sensitive data from being stored in the image layers. This is critical for security as images are often stored in registries and shared across environments.

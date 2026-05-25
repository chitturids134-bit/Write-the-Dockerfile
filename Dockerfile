# Use Node 20 on Alpine for minimal image size
FROM node:20-alpine

# Set working directory
WORKDIR /app

# Copy dependency manifests first for layer caching
COPY package*.json ./

# Install dependencies
RUN npm ci --only=production

# Copy Prisma schema before generating client
COPY prisma ./prisma/

# Generate Prisma Client
RUN npx prisma generate

# Copy remaining source code
COPY . .

# Expose port
EXPOSE 3000

# Start the application
CMD ["node", "src/server.js"]

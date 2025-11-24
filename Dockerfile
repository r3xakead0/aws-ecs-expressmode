# Usa una imagen oficial de Node.js
FROM node:20-alpine

WORKDIR /app

# Copia package.json y package-lock.json (si lo hubiera)
COPY app/package*.json ./

RUN npm install

# Copia todo el código
COPY app/ .

EXPOSE 3000

# Healthcheck a nivel Docker (opcional)
HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 \
  CMD wget -qO- http://localhost:3000/health || exit 1

CMD ["npm", "start"]

# Kauzbox-Server: Handys (HTTP/WebSocket, 8080) und C64 Ultimate (TCP, 6464)
FROM node:22-alpine
ENV NODE_ENV=production HTTP_PORT=8080 C64_PORT=6464 DATA_DIR=/data
WORKDIR /srv/kauzbox/server
COPY server/package.json server/package-lock.json ./
RUN npm ci --omit=dev --no-audit --no-fund
COPY server/ ./
COPY dist/ /srv/kauzbox/dist/
COPY tools/kauz.cfg.txt /srv/kauzbox/tools/
RUN mkdir -p /data && chown node:node /data
USER node
VOLUME /data
EXPOSE 8080 6464
HEALTHCHECK --interval=30s --timeout=4s CMD wget -qO- http://127.0.0.1:8080/health || exit 1
CMD ["node", "server.js"]

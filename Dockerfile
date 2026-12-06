# Тооны сүлжээ: the game page plus a tiny server that settles paid hints.
# Built in GitHub Actions for linux/amd64 and pulled by the Usion game host.
FROM node:22-alpine
ENV NODE_ENV=production PORT=8080
ENV NODE_OPTIONS=--max-old-space-size=48
WORKDIR /app
COPY index.html server.js ./
USER node
EXPOSE 8080
CMD ["node", "server.js"]

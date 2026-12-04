# ReviewFlow 前端镜像（Next.js 多阶段构建）
# 用法：docker compose up -d --build  （项目根目录）

# ---- 构建阶段 ----
FROM node:20-alpine AS builder
WORKDIR /app

# 前端调用后端的地址，在构建时内联进代码；同事本地访问默认 http://localhost:8000
ARG NEXT_PUBLIC_API_BASE_URL=http://localhost:8000
ENV NEXT_PUBLIC_API_BASE_URL=$NEXT_PUBLIC_API_BASE_URL \
    NODE_ENV=production

COPY package*.json ./
RUN npm ci

COPY . .
RUN npm run build

# ---- 运行阶段 ----
FROM node:20-alpine AS runner
WORKDIR /app

ENV NODE_ENV=production

COPY package*.json ./
RUN npm ci --omit=dev

COPY --from=builder /app/.next ./.next
COPY --from=builder /app/next.config.js ./

EXPOSE 3000

CMD ["npx", "next", "start", "-H", "0.0.0.0", "-p", "3000"]

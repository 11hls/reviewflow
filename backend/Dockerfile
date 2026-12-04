# ReviewFlow 后端镜像
# 用法：docker compose up -d --build  （项目根目录）
FROM python:3.13-slim-bookworm

ENV PYTHONUNBUFFERED=1 \
    PYTHONDONTWRITEBYTECODE=1 \
    PIP_NO_CACHE_DIR=1 \
    HF_HUB_DISABLE_TELEMETRY=1

# torch / sentence-transformers 运行时需要 OpenMP
RUN apt-get update \
    && apt-get install -y --no-install-recommends libgomp1 git \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

# 先装依赖，利用 Docker 层缓存：代码不变时不用重装
COPY requirements.txt requirements-local-embedding.txt ./
RUN pip install --upgrade pip \
    && pip install -r requirements.txt -r requirements-local-embedding.txt

# 拷贝后端源码
COPY . .

EXPOSE 8000

# 启动时自动建表（main.py startup 钩子），无需单独跑迁移
CMD ["uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "8000"]

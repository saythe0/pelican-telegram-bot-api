FROM ubuntu:24.04

LABEL org.opencontainers.image.source="https://github.com/tdlib/telegram-bot-api"
LABEL org.opencontainers.image.description="Telegram Bot API Server for Pelican Panel"

ENV DEBIAN_FRONTEND=noninteractive

RUN apt update -y && apt install -y --no-install-recommends \
    build-essential \
    clang \
    cmake \
    gperf \
    git \
    ca-certificates \
    openssl \
    libssl-dev \
    zlib1g-dev \
    tini \
    curl \
    bash \
 && git clone --recursive https://github.com/tdlib/telegram-bot-api.git /tmp/telegram-bot-api \
 && cmake -S /tmp/telegram-bot-api -B /tmp/telegram-bot-api/build -DCMAKE_BUILD_TYPE=Release \
 && cmake --build /tmp/telegram-bot-api/build --target install -j"$(nproc)" \
 && rm -rf /tmp/telegram-bot-api /var/lib/apt/lists/*

RUN useradd -m -d /home/container -s /bin/bash container

ENV USER=container
ENV HOME=/home/container

WORKDIR /home/container

COPY entrypoint.sh /entrypoint.sh

RUN chmod +x /entrypoint.sh \
 && chown container:container /entrypoint.sh \
 && chown -R container:container /home/container

USER container

STOPSIGNAL SIGINT

ENTRYPOINT ["/usr/bin/tini", "-g", "--"]
CMD ["/entrypoint.sh"]
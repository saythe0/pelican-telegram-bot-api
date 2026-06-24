FROM ubuntu:24.04 AS builder

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update -o Acquire::Retries=5 \
    && apt-get install -y --no-install-recommends -o Acquire::Retries=5 \
        git \
        g++ \
        make \
        cmake \
        gperf \
        libssl-dev \
        zlib1g-dev \
        ca-certificates \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /src

RUN git clone --recursive https://github.com/tdlib/telegram-bot-api.git .

RUN mkdir build \
    && cd build \
    && cmake -DCMAKE_BUILD_TYPE=Release .. \
    && cmake --build . --target install -j"$(nproc)"


FROM ubuntu:24.04

LABEL org.opencontainers.image.source="https://github.com/saythe0/pelican-telegram-bot-api"
LABEL org.opencontainers.image.description="Pelican-compatible Telegram Bot API server image"

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update -o Acquire::Retries=5 \
    && apt-get install -y --no-install-recommends -o Acquire::Retries=5 \
        bash \
        ca-certificates \
        libssl3t64 \
        zlib1g \
        libstdc++6 \
        tini \
    && rm -rf /var/lib/apt/lists/*

COPY --from=builder /usr/local/bin/telegram-bot-api /usr/local/bin/telegram-bot-api

RUN useradd -m -d /home/container -s /bin/bash container \
    && mkdir -p /home/container/data /home/container/tmp \
    && chown -R container:container /home/container

COPY --chown=container:container entrypoint.sh /entrypoint.sh

RUN chmod +x /entrypoint.sh

USER container

ENV USER=container HOME=/home/container

WORKDIR /home/container

STOPSIGNAL SIGINT

ENTRYPOINT ["/usr/bin/tini", "-g", "--"]

CMD ["/entrypoint.sh"]
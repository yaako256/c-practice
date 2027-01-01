# C / C++ の練習用コンテナ。ホストには Docker と make 以外を入れない
FROM debian:trixie-slim@sha256:faa19aad47c2bab02ff384beff2e98af8a452d6a089015a639b502e123d48979

# IN_DEV_CONTAINER は、Makefile がホストとコンテナの中を見分けるために使う
ENV TZ=Asia/Tokyo \
    LANG=C.UTF-8 \
    IN_DEV_CONTAINER=1

# slim のイメージは man を入れない設定になっているため、先に外す
RUN rm -f /etc/dpkg/dpkg.cfg.d/docker \
    && apt-get update \
    && apt-get install -y --no-install-recommends \
        clang-format \
        clangd \
        g++ \
        gcc \
        gdb \
        less \
        libc6-dev \
        libncurses-dev \
        ncurses-doc \
        make \
        man-db \
        manpages \
        manpages-dev \
        manpages-ja \
        manpages-ja-dev \
        tzdata \
        valgrind \
    && rm -rf /var/lib/apt/lists/*

# ホストの自分と同じ番号のユーザーで動かし、root のファイルを作らない
ARG UID=1000
ARG GID=1000
RUN groupadd --gid "${GID}" dev \
    && useradd --uid "${UID}" --gid "${GID}" --create-home --shell /bin/bash dev
USER dev

WORKDIR /workspace
CMD ["bash"]

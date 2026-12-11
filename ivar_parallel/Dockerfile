FROM debian:bookworm-slim AS build

ARG SAMTOOLS_VERSION=1.18
ARG HTSLIB_VERSION=1.20

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        autoconf \
        automake \
        build-essential \
        ca-certificates \
        curl \
        libbz2-dev \
        libcurl4-openssl-dev \
        libdeflate-dev \
        liblzma-dev \
        libncurses-dev \
        libssl-dev \
        zlib1g-dev \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /tmp/build

RUN curl -fsSL "https://github.com/samtools/htslib/releases/download/${HTSLIB_VERSION}/htslib-${HTSLIB_VERSION}.tar.bz2" \
        | tar -xj \
    && cd "htslib-${HTSLIB_VERSION}" \
    && ./configure --prefix=/usr/local --enable-libcurl --enable-libdeflate \
    && make -j"$(nproc)" \
    && make install

RUN curl -fsSL "https://github.com/samtools/samtools/releases/download/${SAMTOOLS_VERSION}/samtools-${SAMTOOLS_VERSION}.tar.bz2" \
        | tar -xj \
    && cd "samtools-${SAMTOOLS_VERSION}" \
    && ./configure --prefix=/usr/local --with-htslib=/usr/local \
    && make -j"$(nproc)" \
    && make install

FROM debian:bookworm-slim

LABEL org.opencontainers.image.title="iVar variant calling with parallel processing of regions"

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        bedtools \
        bioawk \
        ivar \
        parallel \
        libbz2-1.0 \
        libcurl4 \
        libdeflate0 \
        liblzma5 \
        libncursesw6 \
        libssl3 \
        zlib1g \
        procps \
    && rm -rf /var/lib/apt/lists/*

COPY --from=build /usr/local/bin/samtools /usr/local/bin/samtools
COPY --from=build /usr/local/lib/libhts.so* /usr/local/lib/

RUN ldconfig \
    && bioawk 'BEGIN { print "ok" }' | grep -Fx "ok" \
    && ivar --version \
    && bedtools --version \
    && parallel --version \
    && samtools --version | head -n 1 | grep -F "samtools ${SAMTOOLS_VERSION}" \
    && samtools --version | grep -F "Using htslib ${HTSLIB_VERSION}"

ENV PATH="/usr/local/bin:${PATH}"

WORKDIR /work

CMD ["bash"]

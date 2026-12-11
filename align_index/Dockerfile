FROM debian:bookworm-slim AS build

ARG BWA_VERSION=0.7.17
ARG MINIMAP2_VERSION=2.26
ARG SAMTOOLS_VERSION=1.18
ARG HTSLIB_VERSION=1.20
ARG SAMBAMBA_VERSION=1.0.1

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

RUN curl -fsSL "https://downloads.sourceforge.net/project/bio-bwa/bwa-${BWA_VERSION}.tar.bz2" \
        -o "bwa-${BWA_VERSION}.tar.bz2" \
    && tar -xjf "bwa-${BWA_VERSION}.tar.bz2" \
    && make -C "bwa-${BWA_VERSION}" -j"$(nproc)" CFLAGS="-O2 -fcommon" \
    && install -m 0755 "bwa-${BWA_VERSION}/bwa" /usr/local/bin/bwa

RUN curl -fsSL "https://github.com/lh3/minimap2/archive/refs/tags/v${MINIMAP2_VERSION}.tar.gz" \
        | tar -xz \
    && make -C "minimap2-${MINIMAP2_VERSION}" -j"$(nproc)" \
    && install -m 0755 "minimap2-${MINIMAP2_VERSION}/minimap2" /usr/local/bin/minimap2

RUN curl -fsSL "https://github.com/biod/sambamba/releases/download/v${SAMBAMBA_VERSION}/sambamba-${SAMBAMBA_VERSION}-linux-amd64-static.gz" \
        -o /tmp/sambamba.gz \
    && gzip -dc /tmp/sambamba.gz > /usr/local/bin/sambamba \
    && chmod 0755 /usr/local/bin/sambamba \
    && rm /tmp/sambamba.gz

FROM debian:bookworm-slim

ARG BWA_VERSION=0.7.17
ARG MINIMAP2_VERSION=2.26
ARG SAMTOOLS_VERSION=1.18
ARG HTSLIB_VERSION=1.20
ARG SAMBAMBA_VERSION=1.0.1

LABEL org.opencontainers.image.title="Alignment, indexing, and sequence tools" \
      org.opencontainers.image.description="Pinned read alignment tools with Samtools linked to HTSlib, plus bioawk and bedtools" \
      org.opencontainers.image.version="bwa-${BWA_VERSION}_minimap2-${MINIMAP2_VERSION}_samtools-${SAMTOOLS_VERSION}_htslib-${HTSLIB_VERSION}_sambamba-${SAMBAMBA_VERSION}_bioawk_bedtools"

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        bedtools \
        bioawk \
        libbz2-1.0 \
        libcurl4 \
        libdeflate0 \
        liblzma5 \
        libncursesw6 \
        libssl3 \
        zlib1g \
        procps \
    && rm -rf /var/lib/apt/lists/*

COPY --from=build /usr/local/bin/bwa /usr/local/bin/bwa
COPY --from=build /usr/local/bin/minimap2 /usr/local/bin/minimap2
COPY --from=build /usr/local/bin/samtools /usr/local/bin/samtools
COPY --from=build /usr/local/bin/bgzip /usr/local/bin/bgzip
COPY --from=build /usr/local/bin/tabix /usr/local/bin/tabix
COPY --from=build /usr/local/bin/sambamba /usr/local/bin/sambamba
COPY --from=build /usr/local/lib/libhts.so* /usr/local/lib/

RUN ldconfig \
    && bwa 2>&1 | grep -F "Version: ${BWA_VERSION}-r1188" \
    && minimap2 --version | grep -Fx "${MINIMAP2_VERSION}-r1175" \
    && samtools --version | head -n 1 | grep -F "samtools ${SAMTOOLS_VERSION}" \
    && samtools --version | grep -F "Using htslib ${HTSLIB_VERSION}" \
    && sambamba --version 2>&1 | grep -F "${SAMBAMBA_VERSION}" \
    && bioawk 'BEGIN { print "ok" }' | grep -Fx "ok" \
    && bedtools --version

ENV PATH="/usr/local/bin:${PATH}"

WORKDIR /work

CMD ["bash"]

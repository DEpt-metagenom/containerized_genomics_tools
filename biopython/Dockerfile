FROM python:3.13-alpine AS builder

RUN apk add --no-cache build-base \
    && pip install --no-cache-dir --no-compile --prefix=/install biopython==1.86

FROM python:3.13-alpine

RUN apk add --no-cache libgcc
RUN apk add --no-cache bash

COPY --from=builder /install/ /usr/local/

ENV PYTHONDONTWRITEBYTECODE=1

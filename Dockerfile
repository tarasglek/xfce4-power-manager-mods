FROM ubuntu:25.10

ENV DEBIAN_FRONTEND=noninteractive

RUN sed -i 's/^Types: deb$/Types: deb deb-src/' /etc/apt/sources.list.d/ubuntu.sources \
 && apt-get update && apt-get install -y --no-install-recommends \
    build-essential \
    devscripts \
    equivs \
    apt-utils \
    ca-certificates \
    curl \
    git \
    gnupg \
    ubuntu-dev-tools \
    dpkg-dev \
    debhelper \
    quilt \
    sudo \
 && rm -rf /var/lib/apt/lists/*

WORKDIR /work

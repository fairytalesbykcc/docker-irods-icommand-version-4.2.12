FROM ubuntu:18.04

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update -qq \
	&& apt-get install -y -qq \
		wget \
		gnupg2 \
		ca-certificates \
		apt-transport-https \
		cmake \
		ninja-build \
		g++ \
		make \
		libkrb5-dev \
	&& mkdir -p /etc/apt/keyrings /etc/apt/sources.list.d \
	&& wget -qO /tmp/irods-signing-key.asc https://packages.irods.org/irods-signing-key.asc \
	&& gpg --dearmor -o /etc/apt/keyrings/renci-irods-archive-keyring.gpg /tmp/irods-signing-key.asc \
	&& echo "deb [signed-by=/etc/apt/keyrings/renci-irods-archive-keyring.gpg arch=amd64] https://packages.irods.org/apt/ bionic main" > /etc/apt/sources.list.d/renci-irods.list \
	&& apt-get update -qq \
	&& apt-get install -y -qq \
		irods-runtime=4.2.12-1~bionic \
		irods-dev=4.2.12-1~bionic \
		irods-externals-clang6.0-0 \
	&& rm -f /tmp/irods-signing-key.asc \
	&& rm -rf /var/lib/apt/lists/*
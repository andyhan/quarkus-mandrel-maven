ARG MANDREL_IMAGE=quay.io/quarkus/ubi10-quarkus-mandrel-builder-image:jdk-25

FROM ${MANDREL_IMAGE}

ARG MAVEN_VERSION=3.10.3
ARG MVND_VERSION=1.0.6
ARG NODE_VERSION=26.15.1

ENV MAVEN_BINARY_URL=https://dlcdn.apache.org/maven/maven-3/${MAVEN_VERSION}/binaries/apache-maven-${MAVEN_VERSION}-bin.tar.gz
ENV MVND_BINARY_URL=https://downloads.apache.org/maven/mvnd/${MVND_VERSION}/maven-mvnd-${MVND_VERSION}-linux-amd64.tar.gz
ENV NODE_BINARY_URL=https://nodejs.org/dist/v${NODE_VERSION}/node-v${NODE_VERSION}-linux-x64.tar.xz

ENV MAVEN_HOME=/opt/maven
ENV M2_HOME=/opt/maven
ENV MVND_HOME=/opt/mvnd
ENV NODE_HOME=/opt/node
ENV PATH="${MVND_HOME}/bin:${MAVEN_HOME}/bin:${NODE_HOME}/bin:${PATH}"
ENV MAVEN_OPTS="-Xmx1024m -Djava.awt.headless=true -Djava.net.preferIPv4Stack=true -Dfile.encoding=UTF-8"
ENV pnpm_config_registry="https://registry.npmmirror.com"

USER root

# Copy standalone pnpm 12 (glibc build for UBI, includes node-gyp)
COPY --from=ghcr.io/pnpm/pnpm:12 /opt/pnpm /opt/pnpm

RUN mkdir -p /opt/maven && curl -fL $MAVEN_BINARY_URL | tar zxv -C /opt/maven --strip-components=1 \
    && mkdir -p /opt/mvnd && curl -fL $MVND_BINARY_URL | tar zxv -C /opt/mvnd --strip-components=1 \
    && mkdir -p /opt/node && curl -fL $NODE_BINARY_URL | tar -xJv -C /opt/node --strip-components=1 \
    && ln -s ${MAVEN_HOME}/bin/mvn /usr/bin/mvn \
    && ln -s ${MVND_HOME}/bin/mvnd /usr/bin/mvnd \
    && ln -s ${NODE_HOME}/bin/node /usr/bin/node \
    && ln -s ${NODE_HOME}/bin/npm /usr/bin/npm \
    && for bin in pnpm pn pnpx pnx; do ln -s "/opt/pnpm/$bin" "/usr/local/bin/$bin"; done \
    && node -v \
    && pnpm -v \
    && microdnf clean all && [ ! -d /var/cache/yum ] || rm -rf /var/cache/yum

#USER 1001

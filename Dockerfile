# syntax=docker/dockerfile:1

ARG JAVA_VERSION=25

# using dev version for now since we need libgcc for QUIC
FROM dhi.io/eclipse-temurin:${JAVA_VERSION}-jdk-dev

COPY .cache /hytale/install

WORKDIR /hytale/data

VOLUME /hytale/data

EXPOSE 5520/tcp
EXPOSE 5520/udp

ENTRYPOINT [ "java", "-XX:AOTCache=/hytale/install/Server/HytaleServer.aot", "-XX:AOTMode=auto", "-XshowSettings:vm", "--enable-native-access=ALL-UNNAMED", "-jar", "/hytale/install/Server/HytaleServer.jar", "--assets=/hytale/install/Assets.zip", "--accept-early-plugins" ]
CMD [ "--allow-op", "--disable-sentry", "--disable-file-watcher" ]

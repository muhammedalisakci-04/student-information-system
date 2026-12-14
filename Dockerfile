FROM ubuntu:24.04 AS build

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        build-essential cmake libpqxx-dev pkg-config \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /opt/sis
COPY CMakeLists.txt ./
COPY include/ include/
COPY src/ src/

RUN cmake -S . -B build -DCMAKE_BUILD_TYPE=Release -DSIS_WITH_LIBPQXX=ON -DBUILD_TESTING=OFF \
    && cmake --build build --parallel

FROM ubuntu:24.04 AS runtime

RUN apt-get update \
    && apt-get install -y --no-install-recommends libpqxx-7.8t64 postgresql-client \
    && rm -rf /var/lib/apt/lists/* \
    && groupadd --gid 65532 sis \
    && useradd --uid 65532 --gid sis --no-create-home --shell /usr/sbin/nologin sis

COPY --from=build /opt/sis/build/sis /usr/local/bin/sis

USER 65532:65532
ENTRYPOINT ["/usr/local/bin/sis"]
CMD ["--help"]

FROM ubuntu:24.04

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        build-essential cmake libpqxx-dev pkg-config \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /opt/sis
COPY CMakeLists.txt ./
COPY include/ include/
COPY src/ src/

RUN cmake -S . -B build -DCMAKE_BUILD_TYPE=Release -DSIS_WITH_LIBPQXX=ON \
    && cmake --build build --parallel

USER 65532:65532
ENTRYPOINT ["/opt/sis/build/sis"]
CMD ["--help"]

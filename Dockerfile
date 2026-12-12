# Build stages: compilers live here and never reach the final image.

# C
FROM alpine:3.25 AS c
RUN apk add --no-cache gcc musl-dev
COPY scripts/script.c /src/script.c
RUN mkdir /out && gcc -O2 /src/script.c -o /out/script.cgi

# C# (.NET 10 with Native AOT: a single native binary, no runtime needed)
FROM alpine:3.25 AS csharp
RUN apk add --no-cache dotnet10-sdk clang build-base zlib-dev
COPY scripts/script.cs /src
RUN dotnet publish /src -c Release --ucr -p:PublishAot=true -o /out

# Go (static binary)
FROM golang:1.27-alpine3.25 AS go
COPY scripts/script.go /src/script.go
RUN CGO_ENABLED=0 go build -ldflags="-s -w" -o /out/script-go /src/script.go

# Java (GraalVM native-image: static native binary linked with musl, no JVM needed)
FROM ghcr.io/graalvm/native-image-community:25-muslib AS java
COPY scripts/script.java /src/script.java
RUN mkdir /out && javac -d /build /src/script.java \
 && native-image --static --libc=musl -cp /build Script -o /out/script-java

# Rust
FROM rust:1.100-alpine3.25 AS rust
COPY scripts/script.rs /src
RUN cargo build --release --manifest-path /src/Cargo.toml

# Final image: just the web server and the interpreters
FROM alpine:3.25
RUN apk add --no-cache lighttpd lua5.3 perl php84 python3 ruby

ARG CGI_BIN=/var/www/localhost/cgi-bin

# lighttpd configuration
COPY lighttpd.conf mod_cgi.conf /etc/lighttpd/

# web pages
COPY index.html /var/www/localhost/htdocs/
COPY assets /var/www/localhost/htdocs/assets

# interpreted scripts (no execute bit needed: lighttpd calls the interpreter)
COPY scripts/script.lua scripts/script.php scripts/script.pl scripts/script.py \
     scripts/script.rb scripts/script.sh ${CGI_BIN}/

# compiled binaries
COPY --from=c      /out/script.cgi                    ${CGI_BIN}/script.cgi
COPY --from=csharp /out/ScriptCGI                     ${CGI_BIN}/script_csharp/ScriptCGI
COPY --from=go     /out/script-go                     ${CGI_BIN}/script_go/script-go
COPY --from=java   /out/script-java                   ${CGI_BIN}/script_java/script-java
COPY --from=rust   /src/target/release/script-rust    ${CGI_BIN}/script_rust/script-rust

EXPOSE 80
# lighttpd opens the access log after switching to the "lighttpd" user,
# so the container's stderr (a pipe owned by root) must accept writes from that user
CMD ["sh", "-c", "chmod o+w /dev/stderr && exec lighttpd -D -f /etc/lighttpd/lighttpd.conf"]

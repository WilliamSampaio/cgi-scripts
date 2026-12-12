# Estágios de build: os compiladores ficam aqui e não vão para a imagem final.

# C
FROM alpine:3.25 AS c
RUN apk add --no-cache gcc musl-dev
COPY scripts/script.c /src/script.c
RUN mkdir /out && gcc -O2 /src/script.c -o /out/script.cgi

# C# (.NET 10, compilado com Native AOT: um único binário nativo, sem runtime)
FROM alpine:3.25 AS csharp
RUN apk add --no-cache dotnet10-sdk clang build-base zlib-dev
COPY scripts/script.cs /src
RUN dotnet publish /src -c Release --ucr -p:PublishAot=true -o /out

# Go (binário estático)
FROM golang:1.27-alpine3.25 AS go
COPY scripts/script.go /src/script.go
RUN CGO_ENABLED=0 go build -ldflags="-s -w" -o /out/script-go /src/script.go

# Java (GraalVM native-image: binário nativo estático com musl, sem JVM)
FROM ghcr.io/graalvm/native-image-community:25-muslib AS java
COPY scripts/script.java /src/script.java
RUN mkdir /out && javac -d /build /src/script.java \
 && native-image --static --libc=musl -cp /build Script -o /out/script-java

# Rust
FROM rust:1.100-alpine3.25 AS rust
COPY scripts/script.rs /src
RUN cargo build --release --manifest-path /src/Cargo.toml

# Imagem final: só o servidor e os interpretadores
FROM alpine:3.25
RUN apk add --no-cache lighttpd lua5.3 perl php84 python3 ruby

ARG CGI_BIN=/var/www/localhost/cgi-bin

# configuração do lighttpd
COPY lighttpd.conf mod_cgi.conf /etc/lighttpd/

# páginas
COPY index.html console.html /var/www/localhost/htdocs/
COPY assets /var/www/localhost/htdocs/assets

# scripts interpretados (não precisam do bit de execução: o lighttpd chama o interpretador)
COPY scripts/script.lua scripts/script.php scripts/script.pl scripts/script.py \
     scripts/script.rb scripts/script.sh console.sh ${CGI_BIN}/

# binários compilados
COPY --from=c      /out/script.cgi                    ${CGI_BIN}/script.cgi
COPY --from=csharp /out/ScriptCGI                     ${CGI_BIN}/script_csharp/ScriptCGI
COPY --from=go     /out/script-go                     ${CGI_BIN}/script_go/script-go
COPY --from=java   /out/script-java                   ${CGI_BIN}/script_java/script-java
COPY --from=rust  /src/target/release/script-rust    ${CGI_BIN}/script_rust/script-rust

EXPOSE 80
# o lighttpd abre o log de acesso depois de trocar para o usuário "lighttpd";
# por isso o stderr do container (um pipe do root) precisa aceitar escrita desse usuário
CMD ["sh", "-c", "chmod o+w /dev/stderr && exec lighttpd -D -f /etc/lighttpd/lighttpd.conf"]

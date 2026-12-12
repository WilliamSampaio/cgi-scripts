<p align="center">
  <img src="assets/banner.svg" alt="cgi-scripts: one web server, many languages" width="640">
</p>

<p align="center">
  <b>English</b> · <a href="README.pt-BR.md">Português</a> · <a href="README.es.md">Español</a>
</p>

<p align="center">
  <img alt="Languages" src="https://img.shields.io/badge/languages-11-8a2be2">
  <img alt="Web server" src="https://img.shields.io/badge/server-lighttpd-1e90ff">
  <img alt="Docker" src="https://img.shields.io/badge/runs%20on-Docker-2496ed?logo=docker&logoColor=white">
  <img alt="Purpose" src="https://img.shields.io/badge/purpose-learning-2ed43a">
  <img alt="License" src="https://img.shields.io/badge/license-MIT-ff8c00">
</p>

---

Ever wondered how websites became interactive before frameworks, app servers and APIs?
The answer is **CGI**, the _Common Gateway Interface_, and this repository shows it working in
**11 languages** on a single web server, started with one command.

Every example is a tiny "Hello world!" program, so the language never gets in the way of the
idea. The idea is simple: **any program that writes to stdout can be a web page.**

## ✨ Quick start

You only need [Docker](https://docs.docker.com/get-docker/) with Docker Compose.

```sh
git clone https://github.com/WilliamSampaio/cgi-scripts.git
cd cgi-scripts
docker compose up --build
```

Open **http://localhost:8888** and click any language. That's it! 🎉

## 🤔 What is CGI?

CGI is a standard from the early 1990s that lets a web server run an **external program** to answer
a request. The server and the program talk through the most universal interface there is:

- **Request in:** the server passes the request details as **environment variables**
  (`REQUEST_METHOD`, `QUERY_STRING`, `REMOTE_ADDR`...) and the request body on **stdin**.
- **Response out:** the program writes **headers**, a **blank line** and the **body** to **stdout**.

```mermaid
sequenceDiagram
    participant B as 🌐 Browser
    participant L as lighttpd
    participant S as script.py
    B->>L: GET /cgi-bin/script.py
    L->>S: starts a new process<br/>(environment variables + stdin)
    S-->>L: headers + blank line + HTML<br/>(stdout)
    L-->>B: HTTP response
```

That's why the logo is a prism 🔺🌈: one beam of white light (the request) goes into the gateway
and comes out as many colors (the languages).

Here is a complete CGI program in Python:

```python
#!/usr/bin/env python3
print("Content-Type: text/html\n")
print("<h1>Hello world!</h1>")
```

## 🗣️ The languages

| Language | Type | Source | URL (after `docker compose up`) |
|---|---|---|---|
| C | compiled (gcc) | [script.c](scripts/script.c) | [/cgi-bin/script.cgi](http://localhost:8888/cgi-bin/script.cgi) |
| C# | compiled (.NET 10 Native AOT) | [script.cs/](scripts/script.cs/Program.cs) | [/cgi-bin/script_csharp/ScriptCGI](http://localhost:8888/cgi-bin/script_csharp/ScriptCGI) |
| Go | compiled (static binary) | [script.go](scripts/script.go) | [/cgi-bin/script_go/script-go](http://localhost:8888/cgi-bin/script_go/script-go) |
| Java | compiled (GraalVM native image) | [script.java](scripts/script.java) | [/cgi-bin/script_java/script-java](http://localhost:8888/cgi-bin/script_java/script-java) |
| Lua | interpreted | [script.lua](scripts/script.lua) | [/cgi-bin/script.lua](http://localhost:8888/cgi-bin/script.lua) |
| Perl | interpreted | [script.pl](scripts/script.pl) | [/cgi-bin/script.pl](http://localhost:8888/cgi-bin/script.pl) |
| PHP | interpreted | [script.php](scripts/script.php) | [/cgi-bin/script.php](http://localhost:8888/cgi-bin/script.php) |
| Python | interpreted | [script.py](scripts/script.py) | [/cgi-bin/script.py](http://localhost:8888/cgi-bin/script.py) |
| Ruby | interpreted | [script.rb](scripts/script.rb) | [/cgi-bin/script.rb](http://localhost:8888/cgi-bin/script.rb) |
| Rust | compiled (cargo) | [script.rs/](scripts/script.rs/src/main.rs) | [/cgi-bin/script_rust/script-rust](http://localhost:8888/cgi-bin/script_rust/script-rust) |
| Shell | interpreted | [script.sh](scripts/script.sh) | [/cgi-bin/script.sh](http://localhost:8888/cgi-bin/script.sh) |

## ⚙️ How it works

**The web server.** [lighttpd](https://www.lighttpd.net/) serves the pages and uses `mod_cgi` to run
anything inside `/cgi-bin/`. In [mod_cgi.conf](mod_cgi.conf), each file extension is mapped to the
program that should run it:

```
".py"  => "/usr/bin/python3",
".php" => "/usr/bin/php84",
""     => ""        # no extension: run the file itself (compiled binaries)
```

**Interpreted vs. compiled.** For scripts, lighttpd calls the interpreter with the script as an
argument. Compiled programs are native executables that lighttpd runs directly.

**The Docker image.** The [Dockerfile](Dockerfile) uses a
[multi-stage build](https://docs.docker.com/build/building/multi-stage/): each compiled language is
built in its own stage with its own toolchain, and only the final binaries are copied into a small
Alpine image with lighttpd and the interpreters. C# and Java are compiled ahead of time
(Native AOT and GraalVM `native-image`), so they start fast, which matters a lot in CGI, where
**every request starts a new process**.

**PHP fun fact.** The PHP command-line binary doesn't send HTTP headers, so
[script.php](scripts/script.php) prints its own `Content-Type` line, just like the other languages.

## 📁 Project structure

```
.
├── assets/            logo (icon.svg) and banner (banner.svg)
├── scripts/           one "Hello world!" per language
├── index.html         home page with links to every example
├── console.html       advanced example: a web console (see below)
├── console.sh         CGI script behind the web console
├── lighttpd.conf      web server configuration
├── mod_cgi.conf       CGI configuration: extension → interpreter
├── Dockerfile         multi-stage build of everything
└── compose.yml        runs the server on port 8888
```

## 🧪 Advanced example: web console

[console.html](console.html) is a page that sends commands to [console.sh](console.sh) with AJAX and
shows their output, like a terminal in the browser. It shows how CGI handles `GET` and `POST`
requests and reads the request body from stdin.

> [!WARNING]
> The console runs **any command** on the server, with no authentication. That's the whole point of
> the demo, but it means you should **never expose this container to the internet** or to networks
> you don't trust. That's why [compose.yml](compose.yml) only listens on `127.0.0.1`: only your
> own machine can reach it.

## ➕ Add your own language

Is your favorite language missing? Adding one is a great first contribution:

1. Write a program that prints `Content-Type: text/html`, a blank line and some HTML.
2. **Interpreted language:** install the interpreter in the final stage of the [Dockerfile](Dockerfile),
   map the extension in [mod_cgi.conf](mod_cgi.conf) and copy the script to `cgi-bin`.
   **Compiled language:** add a build stage to the Dockerfile and copy the binary to `cgi-bin`.
3. Add a link to [index.html](index.html) and a row to the table above.
4. Run `docker compose up --build` and open your page.

## 🤝 Contributing

Issues and pull requests are welcome: new languages, better explanations, translations, fixes.
If you learned something here, a ⭐ helps other people find the project!

## 📄 License

[MIT](LICENSE): use, copy and adapt it freely, including for teaching.

<p align="center">
  <img src="assets/banner.svg" alt="cgi-scripts: um servidor web, várias linguagens" width="640">
</p>

<p align="center">
  <a href="README.md">English</a> · <b>Português</b> · <a href="README.es.md">Español</a>
</p>

<p align="center">
  <img alt="Linguagens" src="https://img.shields.io/badge/linguagens-11-8a2be2">
  <img alt="Servidor web" src="https://img.shields.io/badge/servidor-lighttpd-1e90ff">
  <img alt="Docker" src="https://img.shields.io/badge/roda%20no-Docker-2496ed?logo=docker&logoColor=white">
  <img alt="Propósito" src="https://img.shields.io/badge/prop%C3%B3sito-aprender-2ed43a">
  <img alt="Licença" src="https://img.shields.io/badge/licen%C3%A7a-MIT-ff8c00">
</p>

---

Já se perguntou como os sites ficaram interativos antes dos frameworks, servidores de aplicação e APIs?
A resposta é o **CGI**, a _Common Gateway Interface_, e este repositório mostra ele funcionando em
**11 linguagens** num único servidor web, que sobe com um só comando.

Cada exemplo é um pequeno "Hello world!", para que a linguagem não atrapalhe a ideia.
E a ideia é simples: **qualquer programa que escreve na saída padrão pode ser uma página web.**

## ✨ Começando

Você só precisa do [Docker](https://docs.docker.com/get-docker/) com o Docker Compose.

```sh
git clone https://github.com/WilliamSampaio/cgi-scripts.git
cd cgi-scripts
docker compose up --build
```

Abra **http://localhost:8888** e clique em qualquer linguagem. Pronto! 🎉

## 🤔 O que é CGI?

O CGI é um padrão do início dos anos 1990 que permite a um servidor web executar um **programa externo**
para responder a uma requisição. O servidor e o programa conversam pela interface mais universal que existe:

- **Entrada:** o servidor passa os dados da requisição em **variáveis de ambiente**
  (`REQUEST_METHOD`, `QUERY_STRING`, `REMOTE_ADDR`...) e o corpo da requisição pela **entrada padrão** (stdin).
- **Saída:** o programa escreve os **cabeçalhos**, uma **linha em branco** e o **corpo** na **saída padrão** (stdout).

```mermaid
sequenceDiagram
    participant B as 🌐 Navegador
    participant L as lighttpd
    participant S as script.py
    B->>L: GET /cgi-bin/script.py
    L->>S: inicia um novo processo<br/>(variáveis de ambiente + stdin)
    S-->>L: cabeçalhos + linha em branco + HTML<br/>(stdout)
    L-->>B: resposta HTTP
```

Por isso o logo é um prisma 🔺🌈: um feixe de luz branca (a requisição) entra no gateway
e sai em várias cores (as linguagens).

Este é um programa CGI completo em Python:

```python
#!/usr/bin/env python3
print("Content-Type: text/html\n")
print("<h1>Hello world!</h1>")
```

## 🗣️ As linguagens

| Linguagem | Tipo | Código | URL (depois do `docker compose up`) |
|---|---|---|---|
| C | compilada (gcc) | [script.c](scripts/script.c) | [/cgi-bin/script.cgi](http://localhost:8888/cgi-bin/script.cgi) |
| C# | compilada (.NET 10 Native AOT) | [script.cs/](scripts/script.cs/Program.cs) | [/cgi-bin/script_csharp/ScriptCGI](http://localhost:8888/cgi-bin/script_csharp/ScriptCGI) |
| Go | compilada (binário estático) | [script.go](scripts/script.go) | [/cgi-bin/script_go/script-go](http://localhost:8888/cgi-bin/script_go/script-go) |
| Java | compilada (GraalVM native image) | [script.java](scripts/script.java) | [/cgi-bin/script_java/script-java](http://localhost:8888/cgi-bin/script_java/script-java) |
| Lua | interpretada | [script.lua](scripts/script.lua) | [/cgi-bin/script.lua](http://localhost:8888/cgi-bin/script.lua) |
| Perl | interpretada | [script.pl](scripts/script.pl) | [/cgi-bin/script.pl](http://localhost:8888/cgi-bin/script.pl) |
| PHP | interpretada | [script.php](scripts/script.php) | [/cgi-bin/script.php](http://localhost:8888/cgi-bin/script.php) |
| Python | interpretada | [script.py](scripts/script.py) | [/cgi-bin/script.py](http://localhost:8888/cgi-bin/script.py) |
| Ruby | interpretada | [script.rb](scripts/script.rb) | [/cgi-bin/script.rb](http://localhost:8888/cgi-bin/script.rb) |
| Rust | compilada (cargo) | [script.rs/](scripts/script.rs/src/main.rs) | [/cgi-bin/script_rust/script-rust](http://localhost:8888/cgi-bin/script_rust/script-rust) |
| Shell | interpretada | [script.sh](scripts/script.sh) | [/cgi-bin/script.sh](http://localhost:8888/cgi-bin/script.sh) |

## ⚙️ Como funciona

**O servidor web.** O [lighttpd](https://www.lighttpd.net/) serve as páginas e usa o `mod_cgi` para
executar tudo que está em `/cgi-bin/`. No [mod_cgi.conf](mod_cgi.conf), cada extensão de arquivo é
associada ao programa que deve executá-la:

```
".py"  => "/usr/bin/python3",
".php" => "/usr/bin/php84",
""     => ""        # sem extensão: executa o próprio arquivo (binários compilados)
```

**Interpretadas vs. compiladas.** Para os scripts, o lighttpd chama o interpretador passando o script
como argumento. Os programas compilados são executáveis nativos que o lighttpd roda diretamente.

**A imagem Docker.** O [Dockerfile](Dockerfile) usa um
[build multi-stage](https://docs.docker.com/build/building/multi-stage/): cada linguagem compilada é
construída no seu próprio estágio, com suas próprias ferramentas, e só os binários finais vão para uma
imagem Alpine pequena com o lighttpd e os interpretadores. C# e Java são compilados antecipadamente
(Native AOT e GraalVM `native-image`), então iniciam rápido, o que importa muito no CGI, onde
**cada requisição inicia um processo novo**.

**Curiosidade sobre o PHP.** O binário de linha de comando do PHP não envia cabeçalhos HTTP, então o
[script.php](scripts/script.php) imprime a própria linha `Content-Type`, igual às outras linguagens.

## 📁 Estrutura do projeto

```
.
├── assets/            logo (icon.svg) e banner (banner.svg)
├── scripts/           um "Hello world!" por linguagem
├── index.html         página inicial com links para todos os exemplos
├── console.html       exemplo avançado: um console web (veja abaixo)
├── console.sh         script CGI por trás do console web
├── lighttpd.conf      configuração do servidor web
├── mod_cgi.conf       configuração do CGI: extensão → interpretador
├── Dockerfile         build multi-stage de tudo
└── compose.yml        sobe o servidor na porta 8888
```

## 🧪 Exemplo avançado: console web

O [console.html](console.html) é uma página que envia comandos para o [console.sh](console.sh) via AJAX
e mostra a saída, como um terminal no navegador. Ele mostra como o CGI trata requisições `GET` e `POST`
e lê o corpo da requisição pela entrada padrão.

> [!WARNING]
> O console executa **qualquer comando** no servidor, sem autenticação. Esse é justamente o objetivo
> da demonstração, mas significa que você **nunca deve expor este container na internet** ou em redes
> em que não confia. Por isso o [compose.yml](compose.yml) escuta só em `127.0.0.1`: apenas a sua
> máquina consegue acessá-lo.

## ➕ Adicione sua linguagem

Sua linguagem favorita não está aqui? Adicioná-la é uma ótima primeira contribuição:

1. Escreva um programa que imprima `Content-Type: text/html`, uma linha em branco e um pouco de HTML.
2. **Linguagem interpretada:** instale o interpretador no estágio final do [Dockerfile](Dockerfile),
   associe a extensão no [mod_cgi.conf](mod_cgi.conf) e copie o script para o `cgi-bin`.
   **Linguagem compilada:** adicione um estágio de build no Dockerfile e copie o binário para o `cgi-bin`.
3. Adicione um link no [index.html](index.html) e uma linha na tabela acima.
4. Rode `docker compose up --build` e abra a sua página.

## 🤝 Contribuindo

Issues e pull requests são bem-vindos: novas linguagens, explicações melhores, traduções, correções.
Se você aprendeu algo aqui, uma ⭐ ajuda outras pessoas a encontrar o projeto!

## 📄 Licença

[MIT](LICENSE): use, copie e adapte à vontade, inclusive para ensinar.

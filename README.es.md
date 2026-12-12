<p align="center">
  <img src="assets/banner.svg" alt="cgi-scripts: un servidor web, muchos lenguajes" width="640">
</p>

<p align="center">
  <a href="README.md">English</a> · <a href="README.pt-BR.md">Português</a> · <b>Español</b>
</p>

<p align="center">
  <img alt="Lenguajes" src="https://img.shields.io/badge/lenguajes-11-8a2be2">
  <img alt="Servidor web" src="https://img.shields.io/badge/servidor-lighttpd-1e90ff">
  <img alt="Docker" src="https://img.shields.io/badge/corre%20en-Docker-2496ed?logo=docker&logoColor=white">
  <img alt="Propósito" src="https://img.shields.io/badge/prop%C3%B3sito-aprender-2ed43a">
  <img alt="Licencia" src="https://img.shields.io/badge/licencia-MIT-ff8c00">
</p>

---

¿Alguna vez te preguntaste cómo los sitios web se volvieron interactivos antes de los frameworks, los
servidores de aplicaciones y las APIs? La respuesta es **CGI**, la _Common Gateway Interface_, y este
repositorio la muestra funcionando en **11 lenguajes** en un único servidor web, que se levanta con un
solo comando.

Cada ejemplo es un pequeño "Hello world!", para que el lenguaje no estorbe la idea.
Y la idea es simple: **cualquier programa que escribe en la salida estándar puede ser una página web.**

## ✨ Inicio rápido

Solo necesitas [Docker](https://docs.docker.com/get-docker/) con Docker Compose.

```sh
git clone https://github.com/WilliamSampaio/cgi-scripts.git
cd cgi-scripts
docker compose up --build
```

Abre **http://localhost:8888** y haz clic en cualquier lenguaje. ¡Listo! 🎉

## 🤔 ¿Qué es CGI?

CGI es un estándar de principios de los años 90 que permite a un servidor web ejecutar un
**programa externo** para responder a una petición. El servidor y el programa se comunican por la
interfaz más universal que existe:

- **Entrada:** el servidor pasa los datos de la petición en **variables de entorno**
  (`REQUEST_METHOD`, `QUERY_STRING`, `REMOTE_ADDR`...) y el cuerpo de la petición por la
  **entrada estándar** (stdin).
- **Salida:** el programa escribe las **cabeceras**, una **línea en blanco** y el **cuerpo** en la
  **salida estándar** (stdout).

```mermaid
sequenceDiagram
    participant B as 🌐 Navegador
    participant L as lighttpd
    participant S as script.py
    B->>L: GET /cgi-bin/script.py
    L->>S: inicia un nuevo proceso<br/>(variables de entorno + stdin)
    S-->>L: cabeceras + línea en blanco + HTML<br/>(stdout)
    L-->>B: respuesta HTTP
```

Por eso el logo es un prisma 🔺🌈: un haz de luz blanca (la petición) entra en el gateway
y sale en muchos colores (los lenguajes).

Este es un programa CGI completo en Python:

```python
#!/usr/bin/env python3
print("Content-Type: text/html\n")
print("<h1>Hello world!</h1>")
```

## 🗣️ Los lenguajes

| Lenguaje | Tipo | Código | URL (después de `docker compose up`) |
|---|---|---|---|
| C | compilado (gcc) | [script.c](scripts/script.c) | [/cgi-bin/script.cgi](http://localhost:8888/cgi-bin/script.cgi) |
| C# | compilado (.NET 10 Native AOT) | [script.cs/](scripts/script.cs/Program.cs) | [/cgi-bin/script_csharp/ScriptCGI](http://localhost:8888/cgi-bin/script_csharp/ScriptCGI) |
| Go | compilado (binario estático) | [script.go](scripts/script.go) | [/cgi-bin/script_go/script-go](http://localhost:8888/cgi-bin/script_go/script-go) |
| Java | compilado (GraalVM native image) | [script.java](scripts/script.java) | [/cgi-bin/script_java/script-java](http://localhost:8888/cgi-bin/script_java/script-java) |
| Lua | interpretado | [script.lua](scripts/script.lua) | [/cgi-bin/script.lua](http://localhost:8888/cgi-bin/script.lua) |
| Perl | interpretado | [script.pl](scripts/script.pl) | [/cgi-bin/script.pl](http://localhost:8888/cgi-bin/script.pl) |
| PHP | interpretado | [script.php](scripts/script.php) | [/cgi-bin/script.php](http://localhost:8888/cgi-bin/script.php) |
| Python | interpretado | [script.py](scripts/script.py) | [/cgi-bin/script.py](http://localhost:8888/cgi-bin/script.py) |
| Ruby | interpretado | [script.rb](scripts/script.rb) | [/cgi-bin/script.rb](http://localhost:8888/cgi-bin/script.rb) |
| Rust | compilado (cargo) | [script.rs/](scripts/script.rs/src/main.rs) | [/cgi-bin/script_rust/script-rust](http://localhost:8888/cgi-bin/script_rust/script-rust) |
| Shell | interpretado | [script.sh](scripts/script.sh) | [/cgi-bin/script.sh](http://localhost:8888/cgi-bin/script.sh) |

## ⚙️ Cómo funciona

**El servidor web.** [lighttpd](https://www.lighttpd.net/) sirve las páginas y usa `mod_cgi` para
ejecutar todo lo que está en `/cgi-bin/`. En [mod_cgi.conf](mod_cgi.conf), cada extensión de archivo
se asocia al programa que debe ejecutarla:

```
".py"  => "/usr/bin/python3",
".php" => "/usr/bin/php84",
""     => ""        # sin extensión: ejecuta el propio archivo (binarios compilados)
```

**Interpretados vs. compilados.** Para los scripts, lighttpd llama al intérprete pasando el script
como argumento. Los programas compilados son ejecutables nativos que lighttpd ejecuta directamente.

**La imagen Docker.** El [Dockerfile](Dockerfile) usa un
[build multi-stage](https://docs.docker.com/build/building/multi-stage/): cada lenguaje compilado se
construye en su propia etapa, con sus propias herramientas, y solo los binarios finales pasan a una
imagen Alpine pequeña con lighttpd y los intérpretes. C# y Java se compilan de forma anticipada
(Native AOT y GraalVM `native-image`), así que arrancan rápido, algo muy importante en CGI, donde
**cada petición inicia un proceso nuevo**.

**Curiosidad sobre PHP.** El binario de línea de comandos de PHP no envía cabeceras HTTP, así que
[script.php](scripts/script.php) imprime su propia línea `Content-Type`, igual que los demás lenguajes.

## 📁 Estructura del proyecto

```
.
├── assets/            logo (icon.svg) y banner (banner.svg)
├── scripts/           un "Hello world!" por lenguaje
├── index.html         página de inicio con enlaces a todos los ejemplos
├── console.html       ejemplo avanzado: una consola web (ver abajo)
├── console.sh         script CGI detrás de la consola web
├── lighttpd.conf      configuración del servidor web
├── mod_cgi.conf       configuración de CGI: extensión → intérprete
├── Dockerfile         build multi-stage de todo
└── compose.yml        levanta el servidor en el puerto 8888
```

## 🧪 Ejemplo avanzado: consola web

[console.html](console.html) es una página que envía comandos a [console.sh](console.sh) con AJAX y
muestra su salida, como una terminal en el navegador. Muestra cómo CGI maneja peticiones `GET` y `POST`
y lee el cuerpo de la petición desde la entrada estándar.

> [!WARNING]
> La consola ejecuta **cualquier comando** en el servidor, sin autenticación. Ese es justamente el
> objetivo de la demostración, pero significa que **nunca debes exponer este contenedor a internet**
> ni a redes en las que no confías. Por eso [compose.yml](compose.yml) solo escucha en `127.0.0.1`:
> únicamente tu máquina puede acceder a él.

## ➕ Agrega tu lenguaje

¿Falta tu lenguaje favorito? Agregarlo es una excelente primera contribución:

1. Escribe un programa que imprima `Content-Type: text/html`, una línea en blanco y algo de HTML.
2. **Lenguaje interpretado:** instala el intérprete en la etapa final del [Dockerfile](Dockerfile),
   asocia la extensión en [mod_cgi.conf](mod_cgi.conf) y copia el script a `cgi-bin`.
   **Lenguaje compilado:** agrega una etapa de build al Dockerfile y copia el binario a `cgi-bin`.
3. Agrega un enlace en [index.html](index.html) y una fila en la tabla de arriba.
4. Ejecuta `docker compose up --build` y abre tu página.

## 🤝 Contribuir

Los issues y pull requests son bienvenidos: nuevos lenguajes, mejores explicaciones, traducciones,
correcciones. Si aprendiste algo aquí, una ⭐ ayuda a que otras personas encuentren el proyecto.

## 📄 Licencia

[MIT](LICENSE): úsalo, cópialo y adáptalo libremente, incluso para enseñar.

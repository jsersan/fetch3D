# fetch3D

**Combos encadenados en 3 niveles: país → región → ciudad.**

`fetch3D` es una demo mínima y autocontenida de un selector de ubicación en cascada. El usuario elige un país y, a partir de ahí, se cargan por `fetch()` únicamente las regiones de ese país y después solo las ciudades de esa región. El frontend es una única página HTML con Tailwind CSS desde CDN; el backend son tres endpoints PHP que devuelven JSON desde MySQL usando PDO.

Sin frameworks, sin `npm`, sin build step: se clona, se importa el `.sql`, se ajusta un archivo de configuración y funciona.

- Frontend: `index.html` (HTML + JavaScript vanilla + Tailwind por CDN)
- Backend: PHP + PDO (MySQL/MariaDB), 3 endpoints JSON
- Datos de ejemplo: 3 países, 30 regiones, 240 ciudades (España, Francia, Alemania)
- Estado: prototipo/demo (un único commit inicial), pensado como ejemplo didáctico de combos dependientes

> El nombre hace referencia a los tres combos que se alimentan por `fetch()`. El proyecto no contiene renderizado ni librerías 3D.

## Tabla de contenidos

- [Características](#características)
- [Stack y arquitectura](#stack-y-arquitectura)
- [Estructura del proyecto](#estructura-del-proyecto)
- [Modelo de datos](#modelo-de-datos)
- [API HTTP](#api-http)
- [Requisitos](#requisitos)
- [Instalación](#instalación)
- [Configuración](#configuración)
- [Ejecución](#ejecución)
- [Uso de la interfaz](#uso-de-la-interfaz)
- [Pruebas manuales](#pruebas-manuales)
- [Seguridad y CORS](#seguridad-y-cors)
- [Solución de problemas](#solución-de-problemas)
- [Limitaciones y próximos pasos](#limitaciones-y-próximos-pasos)
- [Contribuir](#contribuir)
- [Licencia](#licencia)

## Características

- **Cascada de tres niveles**: país → región → ciudad, con `regions.country_id` y `cities.region_id` como claves foráneas.
- **Carga bajo demanda**: cada nivel se pide solo cuando el nivel superior cambia; no se precargan las 240 ciudades.
- **Estados coherentes en la UI**: los selects dependientes arrancan `disabled` y se habilitan al haber selección padre. Al cambiar un nivel superior se vacían y se reinician los inferiores.
- **Panel de resumen**: la selección completa solo se muestra cuando los tres niveles tienen valor, y se oculta en cuanto se invalida la cascada.
- **API JSON sin envoltorio**: los endpoints devuelven un array plano de objetos `{ "id", "name" }`, listo para pintar opciones.
- **Orden alfabético en servidor**: todas las consultas usan `ORDER BY name`, así el orden no depende del `id` ni del navegador.
- **CORS abierto**: cabeceras `Access-Control-Allow-Origin: *` en los tres endpoints, para poder consumirlos desde otro origen durante el desarrollo.
- **Esquema reproducible**: `location_selector.sql` crea la base, las tres tablas con `ON DELETE CASCADE` y carga los datos de ejemplo.
- **Cero dependencias de build**: Tailwind entra por CDN; no hay `package.json`, `composer.json` ni transpilación.

## Stack y arquitectura

| Capa | Tecnología | Notas |
| --- | --- | --- |
| Vista | HTML5 + Tailwind CSS 3 (CDN) | Un solo `index.html`, estilos utilitarios |
| Lógica cliente | JavaScript vanilla (`fetch`, `DOMContentLoaded`) | Sin librerías, sin estado global más allá del DOM |
| API | PHP con `PDO` | `require_once 'config.php'` en cada endpoint |
| Datos | MySQL / MariaDB, InnoDB, `utf8mb4` | Esquema y semilla en `location_selector.sql` |
| Servidor sugerido | Apache (MAMP/XAMPP) o `php -S` | Cualquiera que ejecute PHP y sirva ficheros estáticos |

Flujo de una selección completa:

```mermaid
sequenceDiagram
    participant U as Usuario
    participant P as index.html
    participant A as API PHP
    participant D as MySQL

    P->>A: GET /server/get_countries.php
    A->>D: SELECT id, name FROM countries ORDER BY name
    D-->>A: filas
    A-->>P: [{id, name}, ...]
    U->>P: elige país
    P->>A: GET /server/get_regions.php?country_id=1
    A->>D: SELECT ... FROM regions WHERE country_id = ?
    A-->>P: [{id, name}, ...]
    U->>P: elige región
    P->>A: GET /server/get_cities.php?region_id=5
    A->>D: SELECT ... FROM cities WHERE region_id = ?
    A-->>P: [{id, name}, ...]
    U->>P: elige ciudad
    P-->>U: muestra panel "Selección actual"
```

Relaciones entre artefactos:

```mermaid
flowchart LR
    H[index.html] -->|fetch relativo| C[server/get_countries.php]
    H -->|fetch relativo| R[server/get_regions.php]
    H -->|fetch relativo| CI[server/get_cities.php]
    C --> CFG[server/config.php]
    R --> CFG
    CI --> CFG
    CFG --> DB[(MySQL)]
    SQL[location_selector.sql] -->|crea y carga| DB
```

Como las rutas del `fetch` son relativas (`./server/...`), la aplicación funciona igual en la raíz de un host virtual que en un subdirectorio, siempre que `index.html` y `server/` se sirvan desde el mismo origen.

## Estructura del proyecto

```text
fetch3D/
├── index.html                 # UI completa: 3 selects, panel de resumen y lógica fetch
├── location_selector.sql      # DDL + datos de ejemplo (3 países, 30 regiones, 240 ciudades)
├── README.md
├── .DS_Store                  # artefacto de macOS (debería estar ignorado)
└── server/
    ├── config.php             # Conexión PDO (host, dbname, usuario, contraseña)
    ├── get_countries.php      # GET → todos los países
    ├── get_regions.php        # GET ?country_id=N → regiones del país
    ├── get_cities.php         # GET ?region_id=N → ciudades de la región
    └── debug_connection.php   # Utilidad de diagnóstico (HTML, no JSON; ver avisos)
```

| Fichero | Rol | Entrada | Salida |
| --- | --- | --- | --- |
| `index.html` | Vista y controlador de la cascada | Acciones del usuario | DOM actualizado |
| `server/config.php` | Abre la conexión `$conn` (PDO) | — | Variable `$conn` o `exit` con error |
| `server/get_countries.php` | Lista de países | — | JSON `[{id, name}]` |
| `server/get_regions.php` | Regiones de un país | `country_id` (query) | JSON `[{id, name}]` |
| `server/get_cities.php` | Ciudades de una región | `region_id` (query) | JSON `[{id, name}]` |
| `server/debug_connection.php` | Comprueba conexión y tablas, imprime datos | — | HTML de diagnóstico |
| `location_selector.sql` | Esquema + semilla | — | Base `location_selector` |

## Modelo de datos

Tres tablas en cascada, sin tablas puente. Todas usan `InnoDB` y `utf8mb4_unicode_ci`.

```mermaid
erDiagram
    COUNTRIES ||--o{ REGIONS : "country_id"
    REGIONS   ||--o{ CITIES  : "region_id"

    COUNTRIES {
        int id PK
        varchar name "50"
    }
    REGIONS {
        int id PK
        varchar name "100"
        int country_id FK
    }
    CITIES {
        int id PK
        varchar name "100"
        int region_id FK
    }
```

| Tabla | Columnas | Claves y restricciones |
| --- | --- | --- |
| `countries` | `id` INT AUTO_INCREMENT, `name` VARCHAR(50) NOT NULL | `PRIMARY KEY (id)` |
| `regions` | `id` INT AUTO_INCREMENT, `name` VARCHAR(100) NOT NULL, `country_id` INT NOT NULL | `PRIMARY KEY (id)`, índice `country_id`, FK → `countries(id)` `ON DELETE CASCADE` |
| `cities` | `id` INT AUTO_INCREMENT, `name` VARCHAR(100) NOT NULL, `region_id` INT NOT NULL | `PRIMARY KEY (id)`, índice `region_id`, FK → `regions(id)` `ON DELETE CASCADE` |

Volumen de la semilla:

| Tabla | Filas | Detalle |
| --- | --- | --- |
| `countries` | 3 | España, Francia, Alemania |
| `regions` | 30 | 10 por país (ids 1–10 ES, 11–20 FR, 21–30 DE al importar limpio) |
| `cities` | 240 | 8 por región |

Notas del esquema:

- `ON DELETE CASCADE` en ambas FK: borrar un país elimina sus regiones y, en cadena, sus ciudades.
- En `cities.name` hay valores con apóstrofo escapado (por ejemplo `L\'Île-Rousse`), lo que hace obligatorio importar el volcado con un cliente que respete el escape de MySQL.
- La semilla inserta `regions` y `cities` sin `id` explícito y luego referencia `region_id` con números consecutivos (1–30). Eso asume que los `AUTO_INCREMENT` empiezan en 1 y siguen el orden de inserción: al reimportar sobre tablas existentes o tras borrados parciales, los `region_id` dejan de cuadrar. Para un entorno real, conviene fijar ids explícitos o sembrar por nombre.
- El script hace `DROP TABLE IF EXISTS` de `cities`, `regions` y `countries` (en ese orden, respetando las FK): es destructivo, no lo ejecutes sobre una base con datos reales.
- El `CREATE DATABASE IF NOT EXISTS` usa `utf8mb4_unicode_ci`, pero la conexión PDO de `config.php` no declara `charset`, así que el juego de caracteres efectivo lo decide el servidor. Si aparecen acentos corruptos, añade `;charset=utf8mb4` al DSN.

## API HTTP

Convenciones comunes:

- Todos los endpoints son de solo lectura y responden a `GET`.
- `Content-Type: application/json` (los tres la envían; `get_countries.php` y `get_cities.php` añaden `charset=utf-8`).
- Respuesta correcta: array JSON plano, sin envoltorio, ordenado por `name`.
- Errores: objeto `{ "error": "..." }` con código HTTP `400` (falta un parámetro) o `500` (excepción PDO). El mensaje de `500` incluye el texto del driver.
- Los `id` suelen llegar como cadena (`"1"`) porque PDO MySQL usa prepares emulados por defecto; no dependas del tipo, trátalos como identificador opaco.

### `GET /server/get_countries.php`

Sin parámetros. Devuelve todos los países (`SELECT DISTINCT id, name FROM countries ORDER BY name`).

```bash
curl -s http://localhost:8000/server/get_countries.php
```

```json
[
  { "id": "3", "name": "Alemania" },
  { "id": "1", "name": "España" },
  { "id": "2", "name": "Francia" }
]
```

### `GET /server/get_regions.php?country_id={id}`

| Parámetro | Tipo | Obligatorio | Descripción |
| --- | --- | --- | --- |
| `country_id` | entero | Sí | `countries.id` del país seleccionado |

```bash
curl -s "http://localhost:8000/server/get_regions.php?country_id=1"
```

```json
[
  { "id": "1", "name": "Andalucía" },
  { "id": "5", "name": "País Vasco" }
]
```

Sin `country_id`, o con valor vacío, responde `400`:

```json
{ "error": "Se requiere el ID del país" }
```

### `GET /server/get_cities.php?region_id={id}`

| Parámetro | Tipo | Obligatorio | Descripción |
| --- | --- | --- | --- |
| `region_id` | entero | Sí | `regions.id` de la región seleccionada |

```bash
curl -s "http://localhost:8000/server/get_cities.php?region_id=5"
```

```json
[
  { "id": "36", "name": "Barakaldo" },
  { "id": "33", "name": "Bilbao" },
  { "id": "37", "name": "Getxo" }
]
```

Sin `region_id`, o con valor vacío, responde `400`:

```json
{ "error": "Se requiere el ID de la región" }
```

### `GET /server/debug_connection.php`

No forma parte de la API: devuelve HTML (no JSON) y sirve para diagnóstico manual. Comprueba la conexión y la existencia de las tablas `countries` y `regions`, y llega a listar los países con sus ids.

Dos cosas a tener en cuenta antes de usarlo:

1. Apunta a la base `linked_combos`, no a `location_selector`, así que su resultado no valida la configuración que usa la aplicación.
2. Expone información del esquema y del driver en la respuesta. No lo dejes accesible en un despliegue público.

## Requisitos

| Componente | Versión / detalle |
| --- | --- |
| PHP | 7.4 o superior recomendado (8.x probado por la sintaxis usada); extensión `pdo_mysql` habilitada |
| MySQL / MariaDB | MySQL 5.7+ o MariaDB 10.3+ (usa `utf8mb4`, FK `ON DELETE CASCADE`, `int(11)`) |
| Servidor web | Apache con PHP, o el servidor embebido `php -S`, o Nginx + PHP-FPM |
| Navegador | Cualquiera con `fetch` y `DOMContentLoaded` (todos los actuales) |
| Red | Acceso a `cdn.tailwindcss.com` para cargar Tailwind (si no, la página funciona pero sin estilos) |
| Node / Composer | No se necesitan |

El código no usa `composer.json` ni `package.json`: no hay dependencias que instalar en servidor.

## Instalación

1. Clona el repositorio:

   ```bash
   git clone https://github.com/jsersan/fetch3D.git
   cd fetch3D
   ```

2. Crea la base de datos y carga el esquema con los datos de ejemplo. Con el cliente de MySQL:

   ```bash
   mysql -u root -p < location_selector.sql
   ```

   El script ya incluye `CREATE DATABASE IF NOT EXISTS location_selector` y `USE location_selector`, así que no hace falta crearla antes.

3. Alternativa con phpMyAdmin (el volcado se generó con phpMyAdmin 5.2.0):

   - Entra en phpMyAdmin → pestaña **Importar**.
   - Selecciona `location_selector.sql`, formato SQL, juego de caracteres `utf-8`.
   - Ejecuta. Se crearán la base `location_selector` y las tres tablas con sus datos.

4. Ajusta la conexión en `server/config.php` si tu entorno no coincide con los valores por defecto (`localhost:8889`, base `location_selector`, usuario `root`, contraseña `root`). Ver [Configuración](#configuración).

5. Sirve el proyecto con PHP y abre la página. Ver [Ejecución](#ejecución).

Comprobación rápida de que todo está en su sitio:

```bash
curl -s http://localhost:8000/server/get_countries.php
```

Debe devolver el array con Alemania, España y Francia. Si devuelve un texto que empieza por `Error de conexión:`, el problema está en `config.php` o en el servidor MySQL; si devuelve `{"error":"Error al obtener países: ..."}`, la conexión funciona pero falta la base o la tabla.

## Configuración

Toda la configuración vive en `server/config.php`, en cuatro variables:

| Variable | Valor en el repo | Uso |
| --- | --- | --- |
| `$host` | `localhost:8889` | Host y puerto MySQL. El `:8889` es el puerto por defecto de MySQL en MAMP; cámbialo a `localhost` o `localhost:3306` en XAMPP, MySQL nativo o Docker |
| `$dbname` | `location_selector` | Nombre de la base creada por `location_selector.sql` |
| `$username` | `root` | Usuario MySQL |
| `$password` | `root` | Contraseña MySQL |

El DSN construido es `mysql:host=$host;dbname=$dbname`. Dos mejoras recomendadas sobre el fichero actual:

```php
// server/config.php (versión recomendada)
$host     = getenv('DB_HOST') ?: '127.0.0.1';
$port     = getenv('DB_PORT') ?: '3306';
$dbname   = getenv('DB_NAME') ?: 'location_selector';
$username = getenv('DB_USER') ?: 'root';
$password = getenv('DB_PASS') ?: '';

try {
    $conn = new PDO(
        "mysql:host=$host;port=$port;dbname=$dbname;charset=utf8mb4",
        $username,
        $password,
        [PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION]
    );
} catch (PDOException $e) {
    http_response_code(500);
    header('Content-Type: application/json; charset=utf-8');
    echo json_encode(['error' => 'No se pudo conectar a la base de datos']);
    exit;
}
```

Ventajas: `charset=utf8mb4` explícito (acentos y `ñ` correctos), puerto separado del host, credenciales fuera del código y sin volcar el mensaje del driver al cliente.

Si prefieres mantener credenciales en fichero, usa el patrón `config.example.php` versionado + `config.php` real ignorado por git:

```bash
cp server/config.example.php server/config.php
printf 'server/config.php\n.DS_Store\n' >> .gitignore
```

## Ejecución

### Opción A: servidor embebido de PHP (la más rápida)

Desde la raíz del repositorio:

```bash
php -S localhost:8000
```

Abre <http://localhost:8000/>. El servidor embebido sirve `index.html` como estático y ejecuta los `.php` de `server/`.

### Opción B: Apache (MAMP, XAMPP, LAMP)

Copia o enlaza la carpeta del proyecto dentro del `DocumentRoot` (`htdocs`, `www`, o el que uses) y abre `http://localhost/fetch3D/`. Las rutas `./server/...` del `fetch` son relativas, así que funcionan en subdirectorio sin tocar código.

### Opción C: Nginx + PHP-FPM

Configura un `root` que apunte a la carpeta del proyecto y pasa solo `\.php$` a `fastcgi_pass`. `index.html` se sirve directamente.

### No abras `index.html` con doble clic

Si cargas la página como `file://`, el `fetch('./server/get_countries.php')` no ejecuta PHP: el navegador intentará leer el fichero como texto o bloqueará la petición por origen `null`. La vista se queda con el select de países vacío y salta el `alert` de error. Necesitas un origen `http://` con PHP, no el sistema de ficheros.

## Uso de la interfaz

La página tiene tres selects y un panel de resumen oculto por defecto.

| Paso | Acción | Efecto en la UI |
| --- | --- | --- |
| 1 | Se carga la página | Se pide `get_countries.php`; el select de país se rellena. Región y ciudad siguen `disabled` |
| 2 | Se elige un país | Se limpian región y ciudad, se oculta el resumen, se habilita región y se piden sus regiones |
| 3 | Se elige una región | Se limpia ciudad, se oculta el resumen, se habilita ciudad y se piden sus ciudades |
| 4 | Se elige una ciudad | Se muestra el panel con país, región y ciudad |
| 5 | Se vuelve a un valor vacío | Se deshabilita el nivel inferior y se oculta el resumen |

Detalles de comportamiento:

- Volver a "Selecciona un país" deja región y ciudad deshabilitadas y vacías.
- Cambiar de país no arrastra la región anterior: el select se reconstruye con las opciones del nuevo país.
- El panel de resumen solo aparece con los tres valores; no hay envío de formulario ni persistencia, la selección vive en el DOM.
- Los `id` se envían tal cual como query string (`?country_id=2`), sin conversión ni validación en cliente.

## Pruebas manuales

No hay suite automatizada; estas comprobaciones cubren el contrato de la API y el caso feliz de la UI.

```bash
# 1. Países: 3 filas, orden alfabético
curl -s http://localhost:8000/server/get_countries.php | jq 'length, .[].name'

# 2. Regiones de España (id 1 con la semilla limpia)
curl -s "http://localhost:8000/server/get_regions.php?country_id=1" | jq 'length'

# 3. Ciudades del País Vasco (region_id 5 con la semilla limpia)
curl -s "http://localhost:8000/server/get_cities.php?region_id=5" | jq '.[].name'

# 4. Falta el parámetro: debe ser 400 + {"error": ...}
curl -s -o /dev/null -w "%{http_code}\n" http://localhost:8000/server/get_regions.php
curl -s http://localhost:8000/server/get_cities.php

# 5. País inexistente: 200 con array vacío, no error
curl -s "http://localhost:8000/server/get_regions.php?country_id=9999"

# 6. Cabeceras CORS presentes
curl -sI http://localhost:8000/server/get_countries.php | grep -i access-control
```

Resultados esperados: `3` países; `10` regiones para España; las 8 ciudades vascas en orden alfabético; `400` en el caso 4; `[]` en el caso 5; `Access-Control-Allow-Origin: *` en el caso 6.

## Seguridad y CORS

El proyecto es una demo de solo lectura, pero conviene tener claros sus puntos débiles antes de reutilizarlo.

| Punto | Situación actual | Recomendación |
| --- | --- | --- |
| Credenciales | `server/config.php` con `root`/`root` versionado en git | Sacarlas del repo (`config.example.php` + `.gitignore`, o variables de entorno) y usar un usuario MySQL con permisos solo `SELECT` sobre `location_selector` |
| Fichero de debug | `debug_connection.php` accesible por HTTP y volcando nombres de tabla y países | Borrarlo del despliegue o protegerlo; además apunta a otra base (`linked_combos`) |
| Fuga de errores | Los `catch` devuelven `$e->getMessage()` al cliente | Registrar el error en servidor y devolver un mensaje genérico |
| CORS | `Access-Control-Allow-Origin: *` en los tres endpoints | Restringir al origen real del frontend si la API se publica |
| Inyección SQL | Consultas con `prepare`/`bindParam`; los ids se atan como `PDO::PARAM_INT` | Sin cambios: el patrón es correcto. `get_countries.php` no recibe parámetros |
| XSS | El frontend construye `<option>` concatenando `name` en `innerHTML` | Escapar el texto o crear nodos con `textContent`/`new Option()`, sobre todo si los datos dejan de ser de confianza |
| Autenticación | No existe | Añadirla si los datos pasan a ser sensibles; hoy es catálogo público |
| Límite de peticiones | No existe | Caché o rate limit si se expone a Internet |
| Transporte | Sin HTTPS en el ejemplo | Servir por HTTPS en cualquier despliegue real |

Cabeceras que envían hoy los endpoints:

| Endpoint | `Content-Type` | `Access-Control-Allow-Origin` | `Access-Control-Allow-Methods` |
| --- | --- | --- | --- |
| `get_countries.php` | `application/json; charset=utf-8` | `*` | `GET` |
| `get_regions.php` | `application/json` | `*` | `GET, POST` (aunque solo implementa `GET`) |
| `get_cities.php` | `application/json; charset=utf-8` | `*` | `GET` |

No se atiende `OPTIONS`/preflight: al ser peticiones `GET` simples con `fetch` desde otro origen, el navegador no lo necesita; si añades cabeceras propias o `POST`, tendrás que responder al preflight.

## Solución de problemas

| Síntoma | Causa probable | Solución |
| --- | --- | --- |
| `Error de conexión: SQLSTATE[HY000] [2002] Connection refused` | MySQL no escucha en el host/puerto indicado | Revisa `$host`. MAMP usa `8889`, XAMPP y MySQL nativo `3306`, Docker suele requerir `127.0.0.1` y puerto mapeado |
| `Error de conexión: SQLSTATE[HY000] [1049] Unknown database 'location_selector'` | No se importó el `.sql` o se importó en otro servidor | Ejecuta `mysql -u root -p < location_selector.sql` contra el mismo servidor de `config.php` |
| `Access denied for user 'root'@'localhost'` | Usuario o contraseña distintos | Ajusta `$username`/`$password`; en MAMP la contraseña por defecto suele ser `root` |
| El select de países queda vacío y salta un `alert` | La página se abrió como `file://`, o `server/` no se sirve con PHP | Usa `php -S localhost:8000` o Apache; comprueba la ruta `./server/get_countries.php` |
| `500` con `Error al obtener países: ...` | La conexión va bien pero falta una tabla o el nombre de columna no coincide | Verifica que importaste en la base correcta y que existen `countries`, `regions`, `cities` |
| `400` con `Se requiere el ID del país` | Llamada sin `country_id`, o con valor vacío (`country_id=`) | Envía siempre el id del padre; el frontend solo pide regiones cuando hay país |
| Región o ciudad sin opciones | El `id` padre no existe para ese nivel, o los `region_id` de la semilla no cuadran tras reimportar | Comprueba con `SELECT` directo; reimporta el volcado sobre tablas vacías para restaurar los ids 1–30 |
| Acentos corruptos (`EspaÃ±a`) | Charset de conexión distinto de `utf8mb4` | Añade `;charset=utf8mb4` al DSN y asegúrate de que tablas y columnas son `utf8mb4` |
| La página no tiene estilos | `cdn.tailwindcss.com` bloqueado o sin red | Tailwind es solo presentación; la cascada sigue funcionando. Para uso offline, sirve Tailwind en local |
| `debug_connection.php` dice "Tabla 'countries' NO encontrada" pero la app funciona | Ese fichero consulta la base `linked_combos`, no `location_selector` | Ignora su resultado y valida con los endpoints reales o con `mysql` |

Comprobación directa en MySQL, sin pasar por PHP:

```sql
USE location_selector;
SELECT COUNT(*) FROM countries;                      -- 3
SELECT COUNT(*) FROM regions;                        -- 30
SELECT COUNT(*) FROM cities;                         -- 240
SELECT c.name, r.name FROM regions r
  JOIN countries c ON c.id = r.country_id
  WHERE r.id = 5;                                    -- País Vasco
SELECT COUNT(*) FROM cities WHERE region_id = 5;     -- 8
```

## Limitaciones y próximos pasos

Limitaciones conocidas del estado actual:

- Sin pruebas automatizadas ni CI; la validación es manual.
- `debug_connection.php` mezcla bases (`linked_combos`) y no debería viajar a producción.
- Semilla dependiente de `AUTO_INCREMENT` para los `region_id`; frágil ante reimportaciones.
- Sin `charset` en el DSN, sin gestión de errores uniforme y sin ocultar mensajes del driver.
- `.DS_Store` versionado y ausencia de `.gitignore`.
- Sin paginación ni búsqueda: si un país tuviera miles de ciudades, el `<select>` se vuelve inmanejable.
- Sin caché ni ETag: cada cambio de nivel golpea la base.
- Sin persistencia de la selección (ni `localStorage` ni parámetros en la URL) ni envío a un backend.
- Accesibilidad mejorable: no hay `aria-live` para anunciar la carga de opciones ni mensajes de estado accesibles; los `alert()` son bloqueantes.
- Textos solo en español, sin i18n.
- Sin `LICENSE`.

Ideas razonables para continuar:

1. Añadir `server/config.example.php`, `.gitignore` y eliminar `debug_connection.php` del repo.
2. Fijar ids explícitos en la semilla o sembrar por nombre para que el volcado sea idempotente.
3. Devolver `charset=utf8mb4`, errores genéricos y cabeceras CORS configurables.
4. Escapar los nombres en el frontend con `new Option(name, id)` en lugar de `innerHTML`.
5. Convertir los `alert()` en mensajes inline y añadir estados de carga/`aria-busy`.
6. Añadir un endpoint combinado (`get_locations.php`) o caché en cliente con `Map` para evitar peticiones repetidas.
7. Introducir tests de contrato de la API y un `docker-compose` con MySQL + PHP para arrancar en un comando.

## Contribuir

1. Haz fork y crea una rama descriptiva (`feat/cache-cliente`, `fix/utf8mb4`).
2. Mantén el alcance de demo: sin dependencias de build si se puede evitar.
3. Prueba los tres endpoints con los `curl` de [Pruebas manuales](#pruebas-manuales) y describe qué has verificado en el pull request.
4. Abre el PR contra `main` explicando el cambio y su motivación.

Los issues están habilitados en el repositorio para dudas y propuestas.

## Licencia

El repositorio no incluye ningún archivo de licencia, por lo que no se concede permiso explícito de uso, modificación ni redistribución más allá de lo que permita la plataforma. Si vas a reutilizar el código, contacta con el autor o añade una licencia (MIT o Apache-2.0 encajan con este tamaño de proyecto).

Autor: [jsersan](https://github.com/jsersan) · Repositorio: [github.com/jsersan/fetch3D](https://github.com/jsersan/fetch3D)

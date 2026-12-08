# Proyecto Integración Continua

[![CI](https://github.com/buelvasandres/ProyectoIntegracionContinua/actions/workflows/ci.yml/badge.svg)](https://github.com/buelvasandres/ProyectoIntegracionContinua/actions/workflows/ci.yml)

Plataforma de dos contenedores que se comunican entre sí, con integración continua en Jenkins y GitHub Actions, y con Travis CI configurado.

- **api**: aplicación web en PHP 8.2 (servidor integrado de PHP) que responde en el puerto 5000.
- **db**: base de datos PostgreSQL 16, donde la API guarda y consulta la información.

Los dos servicios se ejecutan con Docker Compose en la red interna `backend`. Solo la API es accesible desde el equipo; la base de datos queda protegida dentro de la red.

## Requisitos

- [Docker Desktop](https://www.docker.com/products/docker-desktop/) (incluye Docker Compose)
- Git

## Cómo ejecutarlo

1. Clonar el repositorio:

   ```bash
   git clone https://github.com/buelvasandres/ProyectoIntegracionContinua.git
   cd ProyectoIntegracionContinua
   ```

2. Crear el archivo de variables de entorno a partir del ejemplo:

   ```bash
   cp .env.example .env
   ```

3. Construir y levantar los contenedores:

   ```bash
   docker compose up --build -d
   ```

4. Abrir en el navegador `http://localhost:5000/health`. Si responde, todo está funcionando.

5. Para ejecutar las mismas pruebas que usan los pipelines:

   ```bash
   sh ci/pruebas.sh
   ```

Para detener los contenedores: `docker compose down` (agregar `-v` para borrar también los datos).

## Endpoints

| Método | Ruta        | Descripción |
| ------ | ----------- | ----------- |
| GET    | `/health`   | Verifica que la API está activa, sin consultar la base de datos. |
| GET    | `/usuarios` | Lista los usuarios y devuelve los datos en `data`. |
| POST   | `/usuarios` | Crea un usuario. Recibe `nombre`, `apellido`, `edad` y `sexo` en JSON y devuelve el registro creado en `data`. |

Las respuestas tienen un campo `status` (`ok` o `error`). La creación valida que todos los campos sean obligatorios, que `edad` sea un entero no negativo, y que `nombre` y `apellido` tengan hasta 100 caracteres y `sexo` hasta 10. Los errores de validación devuelven HTTP 400; los errores de conexión con la base de datos devuelven HTTP 503.

## Integración continua

Los pipelines construyen las imágenes, levantan los dos contenedores y comprueban que la API responda, lea de PostgreSQL, escriba un registro nuevo y que ese registro quede guardado.

| Herramienta | Archivo de configuración | Dónde se ejecuta | Cuándo se ejecuta |
| ----------- | ------------------------ | ---------------- | ----------------- |
| Jenkins | `Jenkinsfile`, `docker-compose.ci.yml` | Servidor propio en Docker (carpeta `jenkins/`) | Escaneo periódico del repositorio (Multibranch Pipeline) |
| Travis CI | `.travis.yml` | Máquinas virtuales de Travis CI | Configurado para cada push a `main`, `develop` o `feature/*`; sin ejecución (ver nota) |
| GitHub Actions | `.github/workflows/ci.yml` y `ci/pruebas.sh` | Máquinas virtuales de GitHub | Cada push a `main`, `develop` o `feature/**` y cada Pull Request |

> **¿Y Travis CI?** El repositorio está activado en Travis CI y el archivo `.travis.yml` está listo, pero Travis CI ya no ofrece un plan de prueba gratuito y exige contratar un plan de pago para ejecutar builds. El equipo decidió no hacerlo; con activar un plan, el pipeline funciona sin cambios.
>
> **¿Y CodeShip?** No se implementó: CloudBees retiró CodeShip el 31 de enero de 2026 y ya no acepta cuentas nuevas. En su lugar se usa GitHub Actions, que es gratuito para repositorios públicos y no requiere cuentas adicionales. La justificación completa está en el documento de la entrega.

### Levantar Jenkins

```bash
cd jenkins
docker compose up -d --build
```

La interfaz queda en `http://localhost:8080`. El pipeline se configura como Multibranch Pipeline apuntando a este repositorio.

## Flujo de trabajo con Git

- `main`: versión estable que se entrega. Cada entrega se marca con una versión (por ejemplo, `v1.0`).
- `develop`: integración del trabajo del equipo.
- `feature/<tema>`: una rama por tarea, creada a partir de `develop`.

Los cambios entran a `develop` y a `main` solo por Pull Request, con la aprobación de otro integrante. Los mensajes de commit usan prefijos: `feat:` (función nueva), `fix:` (corrección), `docs:` (documentación) y `chore:` (mantenimiento).

## Estructura del proyecto

```
├── .github/workflows/ci.yml   # Pipeline de GitHub Actions
├── api/                       # Código y Dockerfile de la API
├── ci/pruebas.sh              # Pruebas de la API que ejecuta GitHub Actions
├── db/                        # Dockerfile y script inicial de la base de datos
├── docs/evidencias/           # Capturas de las pruebas
├── jenkins/                   # Jenkins en Docker
├── .env.example               # Variables de ejemplo (no subir el .env real)
├── .travis.yml                # Pipeline de Travis CI
├── docker-compose.yml         # Define y conecta los dos contenedores
├── docker-compose.ci.yml      # Ajustes de Compose para Jenkins
├── Jenkinsfile                # Pipeline de Jenkins
└── README.md
```

## Integrantes

| Nombre          | Rol                          |
| --------------- | ---------------------------- |
| Andres Buelvas  | Gestión del repositorio      |
| Juan David      | Contenedor de la API         |
| Henry Gomez     | Contenedor de base de datos  |
| Victor Mateuz   | Orquestación y pruebas       |
| Juan Castro     | Orquestación y pruebas       |

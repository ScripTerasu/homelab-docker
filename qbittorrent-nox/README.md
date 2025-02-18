# qBittorrent-nox Docker Compose Setup

Este repositorio contiene la configuración necesaria para desplegar un contenedor Docker que ejecuta **qbittorrent-nox**, una versión sin interfaz gráfica del cliente de torrent qBittorrent.

## Requisitos

- Docker instalado en tu sistema.
- Docker Compose instalado en tu sistema.

## Configuración

### Variables de Entorno

- **`PGID`**: ID del grupo del usuario que ejecuta el proceso dentro del contenedor. Asegúrate de que coincida con el ID del grupo en tu sistema host.
- **`PUID`**: ID del usuario que ejecuta el proceso dentro del contenedor. Asegúrate de que coincida con el ID del usuario en tu sistema host.
- **`QBT_WEBUI_PORT`**: Puerto interno para la interfaz web de qBittorrent (por defecto: `8080`).
- **`TZ`**: Zona horaria del contenedor (por defecto: `America/Santiago`).

### Puertos

- **`6881:6881/tcp`**: Puerto para el tráfico TCP de BitTorrent.
- **`6881:6881/udp`**: Puerto para el tráfico UDP de BitTorrent.
- **`32768:8080/tcp`**: Puerto para acceder a la interfaz web desde el host.

### Volúmenes

- **`/share/Docker/qBittorrent-nox/config:/config`**: Volumen para persistir la configuración de qBittorrent.
- **`/share/Download:/downloads`**: Volumen para almacenar los archivos descargados.

## Uso

1. Clona este repositorio o copia el archivo `docker-compose.yml` en tu sistema.
2. Asegúrate de que las rutas de los volúmenes sean correctas y que los directorios existan en tu sistema host.
3. Ejecuta el siguiente comando para iniciar el servicio:

   ```bash
   docker-compose up -d
# Deploy en VPS (demo pública)

## Objetivo

Publicar Oracle APEX detrás de Caddy con HTTPS en:

`https://apex.titancloud-enterprise.com`

## Prerrequisitos

1. DNS A record: `apex.titancloud-enterprise.com` → IP del VPS
2. Docker + Docker Compose en el VPS
3. Proxy Caddy existente (`proxy-caddy-1`) con `host.docker.internal`

## Pasos

```bash
# En el VPS
mkdir -p /opt/apps/oracle-apex-portfolio
# Subir este repo (scripts + deploy/) a esa ruta

cd /opt/apps/oracle-apex-portfolio/deploy
cp .env.example .env   # editar ORACLE_PWD / APEX_ADMIN_PWD
docker compose -f docker-compose.vps.yml up -d

# Agregar bloque Caddy (ver caddy-snippet.caddy)
# Luego:
docker exec proxy-caddy-1 caddy reload --config /etc/caddy/Caddyfile
```

## Seguridad

- Oracle (1521) y ORDS solo escuchan en `127.0.0.1` del VPS.
- El público entra solo por HTTPS vía Caddy.
- No subir `.env` ni `VAULT.ENV` a GitHub.

## Post-install APEX

Después del primer arranque (puede tardar 10–20 min por imágenes Oracle):

1. Instalar APEX en FREEPDB1 (si la imagen no lo trae).
2. Crear workspace `GESTION_PROYECTOS`.
3. Cargar scripts `01_create_schema.sql` y `03_load_data_clean.sql`.
4. Crear app en App Builder y exportar a `apps/`.

# Deployment

Compose file for a host behind a reverse proxy: `docker-compose.vps.yml`.

## Ports

| Port | Binding | Service |
|------|---------|---------|
| `1521` | `127.0.0.1` | Oracle listener (not public) |
| `18083` | host | ORDS (proxied by Caddy) |

## Example Caddy site

```caddy
apex.example.com {
	reverse_proxy host.docker.internal:18083
}
```

See `caddy-snippet.caddy` for a concrete host name used in this environment.

## Steps

```bash
cd deploy
cp .env.example .env
# set ORACLE_PWD and APEX_ADMIN_PWD

docker compose -f docker-compose.vps.yml up -d
```

After the database is ready:

```bash
docker exec -i oracle-apex-portfolio sqlplus -s sys/${ORACLE_PWD}@FREEPDB1 as sysdba < ../scripts/01_schema.sql
docker exec -i oracle-apex-portfolio sqlplus -s sys/${ORACLE_PWD}@FREEPDB1 as sysdba < ../scripts/02_package.sql
docker exec -i oracle-apex-portfolio sqlplus -s sys/${ORACLE_PWD}@FREEPDB1 as sysdba < ../scripts/03_seed.sql
```

Install APEX in the PDB if the image does not include it, create a workspace mapped to `COMPRAS_APP`, then build or import the APEX application under `apps/`.

## Notes

- Do not commit `.env` or host vault files.
- Prefer proxy TLS termination; keep the database port off the public interface.

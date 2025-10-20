# Caddy with OVH DNS Provider

[![Build Caddy with OVH DNS Provider](https://github.com/felipeleon73/caddy-ovh/actions/workflows/build-caddy.yml/badge.svg)](https://github.com/felipeleon73/caddy-ovh/actions/workflows/build-caddy.yml)

Multiarch Docker image of Caddy with OVH DNS challenge support, automatically updated weekly with the latest stable versions.

## 🚀 Features

- ✅ **Caddy Server** - Latest stable version
- ✅ **OVH DNS Provider** - For DNS-01 ACME challenge
- ✅ **Multiarch** - Support for amd64, arm64, arm/v7
- ✅ **Automatic updates** - Weekly builds with latest versions
- ✅ **Automatic certificates** - Let's Encrypt with DNS challenge
- ✅ **Debug support** - Bash shell included for troubleshooting

## 📦 Supported Architectures

- `linux/amd64` - x86_64
- `linux/arm64` - ARM 64-bit (Raspberry Pi 4/5, Apple Silicon)
- `linux/arm/v7` - ARM 32-bit (Raspberry Pi 3)

## 🔧 Prerequisiti OVH

Prima di utilizzare l'immagine, devi creare le credenziali API OVH:

1. Vai su [OVH API Console](https://www.ovh.com/auth/api/createToken)
2. Compila i campi:
   - **Application name**: `caddy-dns`
   - **Application description**: `Caddy DNS Challenge`
   - **Validity**: `Unlimited`
   - **Rights**:
     - `GET /domain/zone/*`
     - `POST /domain/zone/*`
     - `DELETE /domain/zone/*`
3. Annota le credenziali generate:
   - Application Key
   - Application Secret
   - Consumer Key

### Endpoint OVH per regione

- Europa: `ovh-eu`
- Canada: `ovh-ca`
- USA: `ovh-us`

## 🐳 Utilizzo con Docker

### Quick Start

```bash
docker run -d \
  --name caddy \
  -p 80:80 \
  -p 443:443 \
  -p 443:443/udp \
  -v $PWD/Caddyfile:/etc/caddy/Caddyfile \
  -v caddy_data:/data \
  -v caddy_config:/config \
  -e OVH_ENDPOINT=ovh-eu \
  -e OVH_APPLICATION_KEY=your_app_key \
  -e OVH_APPLICATION_SECRET=your_app_secret \
  -e OVH_CONSUMER_KEY=your_consumer_key \
  ghcr.io/felipeleon73/caddy-ovh:latest
```

### Docker Compose

Crea un file `docker-compose.yml`:

```yaml
version: '3.8'

services:
  caddy:
    image: ghcr.io/felipeleon73/caddy-ovh:latest
    container_name: caddy
    restart: unless-stopped
    ports:
      - "80:80"
      - "443:443"
      - "443:443/udp"  # HTTP/3
    environment:
      - OVH_ENDPOINT=ovh-eu
      - OVH_APPLICATION_KEY=${OVH_APPLICATION_KEY}
      - OVH_APPLICATION_SECRET=${OVH_APPLICATION_SECRET}
      - OVH_CONSUMER_KEY=${OVH_CONSUMER_KEY}
    volumes:
      - ./Caddyfile:/etc/caddy/Caddyfile
      - caddy_data:/data
      - caddy_config:/config
    networks:
      - web

volumes:
  caddy_data:
  caddy_config:

networks:
  web:
    external: true
```

Crea un file `.env` nella stessa directory:

```env
OVH_APPLICATION_KEY=your_application_key
OVH_APPLICATION_SECRET=your_application_secret
OVH_CONSUMER_KEY=your_consumer_key
```

Avvia il container:

```bash
docker-compose up -d
```

## 📝 Configurazione Caddyfile

### Esempio base

```
example.com {
    tls {
        dns ovh {
            endpoint {$OVH_ENDPOINT}
            application_key {$OVH_APPLICATION_KEY}
            application_secret {$OVH_APPLICATION_SECRET}
            consumer_key {$OVH_CONSUMER_KEY}
        }
    }
    
    reverse_proxy localhost:8080
}
```

### Esempio con wildcard

```
*.example.com {
    tls {
        dns ovh {
            endpoint {$OVH_ENDPOINT}
            application_key {$OVH_APPLICATION_KEY}
            application_secret {$OVH_APPLICATION_SECRET}
            consumer_key {$OVH_CONSUMER_KEY}
        }
    }
    
    @app host app.example.com
    handle @app {
        reverse_proxy app:3000
    }
    
    @api host api.example.com
    handle @api {
        reverse_proxy api:8080
    }
}
```

### Esempio con file server

```
files.example.com {
    tls {
        dns ovh {
            endpoint {$OVH_ENDPOINT}
            application_key {$OVH_APPLICATION_KEY}
            application_secret {$OVH_APPLICATION_SECRET}
            consumer_key {$OVH_CONSUMER_KEY}
        }
    }
    
    root * /var/www/html
    file_server browse
}
```

### Esempio con più domini

```
example.com, www.example.com {
    tls {
        dns ovh {
            endpoint {$OVH_ENDPOINT}
            application_key {$OVH_APPLICATION_KEY}
            application_secret {$OVH_APPLICATION_SECRET}
            consumer_key {$OVH_CONSUMER_KEY}
        }
    }
    
    redir https://example.com{uri} permanent
}

app.example.com {
    tls {
        dns ovh {
            endpoint {$OVH_ENDPOINT}
            application_key {$OVH_APPLICATION_KEY}
            application_secret {$OVH_APPLICATION_SECRET}
            consumer_key {$OVH_CONSUMER_KEY}
        }
    }
    
    reverse_proxy app:3000
}
```

## 🔒 Sicurezza

### Gestione delle credenziali

**NON** committare mai le credenziali nel repository. Usa sempre:

1. File `.env` (aggiungi al `.gitignore`)
2. Docker secrets
3. Variabili d'ambiente del sistema

### Docker Secrets (Swarm/Kubernetes)

```yaml
version: '3.8'

services:
  caddy:
    image: ghcr.io/felipeleon73/caddy-ovh:latest
    secrets:
      - ovh_app_key
      - ovh_app_secret
      - ovh_consumer_key
    environment:
      - OVH_ENDPOINT=ovh-eu
      - OVH_APPLICATION_KEY_FILE=/run/secrets/ovh_app_key
      - OVH_APPLICATION_SECRET_FILE=/run/secrets/ovh_app_secret
      - OVH_CONSUMER_KEY_FILE=/run/secrets/ovh_consumer_key

secrets:
  ovh_app_key:
    external: true
  ovh_app_secret:
    external: true
  ovh_consumer_key:
    external: true
```

## 🛠️ Troubleshooting

### Verificare i log

```bash
docker logs caddy
```

### Testare la configurazione

```bash
docker exec caddy caddy validate --config /etc/caddy/Caddyfile
```

### Ricaricare la configurazione

```bash
docker exec caddy caddy reload --config /etc/caddy/Caddyfile
```

### Errori comuni

#### "authentication failed"
- Verifica che le credenziali OVH siano corrette
- Controlla che l'endpoint sia quello giusto per la tua regione

#### "no such host"
- Assicurati che il dominio sia configurato su OVH
- Verifica che i DNS siano propagati

#### "timeout"
- Controlla che le porte 80 e 443 siano aperte
- Verifica il firewall del server

## 📊 Versioni

Le immagini sono taggate come:

- `latest` - Ultima build
- `v2.8.4` - Versione specifica di Caddy
- `v2.8.4-ovh-v0.3.0` - Versione Caddy + versione provider OVH

Esempio:

```bash
docker pull ghcr.io/felipeleon73/caddy-ovh:latest
docker pull ghcr.io/felipeleon73/caddy-ovh:v2.8.4
docker pull ghcr.io/felipeleon73/caddy-ovh:v2.8.4-ovh-v0.3.0
```

## 🔄 Aggiornamenti

L'immagine viene automaticamente ribuildata ogni lunedì con le ultime versioni stabili di:
- Caddy Server
- OVH DNS Provider

Per aggiornare manualmente:

```bash
docker-compose pull
docker-compose up -d
```

## 📚 Risorse utili

- [Documentazione Caddy](https://caddyserver.com/docs/)
- [Caddy DNS OVH](https://github.com/caddy-dns/ovh)
- [OVH API](https://api.ovh.com/)
- [Let's Encrypt](https://letsencrypt.org/)

## 🤝 Contribuire

Contributi, issues e feature requests sono benvenuti!

## 📄 Licenza

Questo progetto segue la licenza dei progetti upstream:
- [Caddy](https://github.com/caddyserver/caddy) - Apache 2.0
- [OVH DNS Provider](https://github.com/caddy-dns/ovh) - Apache 2.0

## ⭐ Supporto

Se questo progetto ti è stato utile, considera di dargli una stella! ⭐
# Tunnel V4.1-New โ€” Public GitHub Package

This package was generated from the local Tunnel-V4.1-New project.

## Removed from the public package

- Local settings.json
- .env files and tunnel credentials
- runtime and logs
- local workspace data
- local project/provider configuration
- secret/credential files
- PID files
- private tunnel ID

The tunnel ID in `tunnel/gptwork.yaml` is replaced with `YOUR_TUNNEL_ID`.

## Before running

1. Create your own `config/settings.json` from `config/settings.example.json`.
2. Create your own `tunnel/.env` with your credentials.
3. Set your own tunnel ID in `tunnel/gptwork.yaml`.
4. Never commit API keys, tokens, `.env` files or other credentials.

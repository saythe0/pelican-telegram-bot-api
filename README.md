# Telegram Bot API Pelican Image

Docker image for running the official [Telegram Bot API server](https://github.com/tdlib/telegram-bot-api) inside [Pelican Panel](https://pelican.dev/).

The image is built from Ubuntu 24.04 and is compatible with Pelican/Wings runtime conventions:

- user: `container`
- home directory: `/home/container`
- startup command from `STARTUP`
- runtime data in `/home/container/data`
- temporary files in `/home/container/tmp`

## Image

After GitHub Actions builds the image, it is published to GitHub Container Registry:

```text
ghcr.io/saythe0/pelican-telegram-bot-api:latest
```
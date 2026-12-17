# Deploy na HostGator

O workflow `.github/workflows/deploy.yml` faz validação de PHP/JavaScript e envia o código por SSH quando há push na branch `main`.

Configure estes GitHub Actions Secrets:

- `HOSTGATOR_HOST`
- `HOSTGATOR_PORT` — normalmente `2222` em hospedagem compartilhada
- `HOSTGATOR_USER`
- `HOSTGATOR_PATH` — diretório absoluto do site
- `HOSTGATOR_SSH_KEY`

No servidor, mantenha `api/config.local.php` criado e preenchido. O deploy preserva esse arquivo e também não sobrescreve `api/src/img/`, `uploads/`, `storage/` ou `media/`.

O workflow não usa exclusão global (`--delete`), não altera o banco e não executa migrações.

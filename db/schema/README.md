Снимок PostgreSQL создаёт pg_dump перед и после доставки. Команда из корня проекта на агенте с доступом к БД TEST:

```sh
docker exec "$(docker ps -q --filter label=com.docker.compose.project=alpha-test --filter label=com.docker.compose.service=db)" pg_dump -U alpha -d alpha --schema-only --no-owner --no-acl --exclude-table=public.flyway_schema_history > db/schema/postgresql.sql
```
Версии V1, V2, V3 задают исходные таблицы, регион и индекс. На старых непустых стендах до первой регистрации в Flyway следует сравнить дамп со схемой V1. Автоматический baseline отключён.

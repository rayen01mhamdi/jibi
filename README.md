# Jibi

Jibi is a personal-finance project in development. This repository contains the
available Java backend source for authentication and account management, plus
the GraphQL schema and MySQL/Flyway data model.

## Technology

- Java 21 and Spring Boot
- GraphQL
- Spring Security and JWT
- Spring Data JPA
- MySQL and Flyway

The backend source is a work in progress; no frontend was included in this
repository.

## Configuration

Set these environment variables before configuring a local database:

- `DB_URL` (defaults to `jdbc:mysql://localhost:3306/jibi`)
- `DB_USERNAME`
- `DB_PASSWORD`
- `JWT_SECRET` (use a private random secret of at least 32 characters)
- `JWT_EXPIRATION_MINUTES` (defaults to `120`)
- `CORS_ORIGINS` (defaults to `http://localhost:5173`)

No database password or JWT secret is included in this repository.

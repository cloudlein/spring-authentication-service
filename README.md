# Authentication Service

A robust, enterprise-grade authentication service built with Spring Boot, designed using Hexagonal Architecture (Ports and Adapters). This service supports local authentication, OAuth2 integration (Google/GitHub), Refresh Token rotation, and OTP-based verification via Resend.dev.

## Architecture Overview

This project implements **Hexagonal Architecture** to ensure high maintainability, testability, and decoupling from external infrastructures.

### Core Principles
- **Domain Layer:** Contains core business entities and repository interfaces (Ports). It remains independent of any frameworks.
- **Application Layer:** Orchestrates business logic through Use Cases and Services.
- **Infrastructure Layer:** Implements outbound adapters, such as persistence (JPA/PostgreSQL), external API integrations (Resend.dev), and security providers (JWT).
- **Web/API Layer:** Inbound adapters (Controllers) that handle HTTP requests and map them to application use cases.

## Project Structure

```text
src/main/java/com/learn/auth/authentication_service/
├── domain/                         # Core Business Logic
│   ├── model/                      # Domain Entities
│   └── repository/                 # Port: Repository Interfaces
├── application/                    # Application Use Cases
│   ├── service/                    # Service Implementations
│   └── dto/                        # Data Transfer Objects
├── infrastructure/                 # External Adapters
│   ├── config/                     # Framework & Security Config
│   ├── security/                   # JWT & OAuth2 Implementation
│   └── external/                   # Third-party Integrations (Resend)
└── web/                            # Inbound Adapters
    └── controller/                 # REST Controllers
```

## Features

- **Identity Management:** Multi-provider support (Local, Google, GitHub).
- **Security:** Stateless JWT-based authentication.
- **Token Rotation:** Advanced Refresh Token policy with automatic revocation on reuse/refresh.
- **OTP Verification:** Email-based verification using Resend.dev.
- **High Performance:** Optimized PostgreSQL schema with UUID primary keys and strategic indexing.

## Prerequisites

- Java 21+
- Docker & Docker Compose
- Gradle 8.x+
- Resend.dev API Key

## Getting Started

### 1. Database Setup

The project uses PostgreSQL as the primary data store. You can spin up the database instance using the provided Docker Compose configuration.

```bash
docker-compose up -d
```

### 2. Environment Configuration

The application relies on environment variables for configuration. Create a `.env` file by copying the provided example:

```bash
cp .env.example .env
```

Key variables in `.env`:
- `POSTGRES_DB`, `POSTGRES_USER`, `POSTGRES_PASSWORD`: Database credentials.
- `JWT_SECRET`, `JWT_EXPIRATION`: Security tokens configuration.
- `RESEND_API_KEY`: API key for Resend.dev integration.
- `SPRING_PROFILES_ACTIVE`: Set to `dev` for local development.

### 3. Running the Application

Once the database is running and environment variables are set, start the application:

```bash
./gradlew bootRun
```

## Database Schema & Migrations

The service uses **Flyway** for database version control. Migrations are located in `src/main/resources/db/migration` and are automatically executed on startup.

The persistence layer is optimized for high-concurrency access:
- **UUIDs:** All primary keys use UUID v4 (generated via `gen_random_uuid()` at the database level).
- **Indexing:**
    - `users`: Unique index on `email`, composite index on `provider/provider_id`.
    - `refresh_tokens`: Unique index on `token`, b-tree indexes on `user_id` and `expiry_date`.
    - `otp_codes`: Composite index on `email/type` and index on `expiry_date`.

## API Documentation

| Endpoint | Method | Description |
| :--- | :--- | :--- |
| `/api/v1/auth/register` | POST | Register new user and trigger OTP |
| `/api/v1/auth/verify-otp` | POST | Verify email via OTP |
| `/api/v1/auth/login` | POST | Authenticate and receive tokens |
| `/api/v1/auth/refresh` | POST | Rotate refresh token |
| `/oauth2/authorization/{provider}` | GET | Initiate OAuth2 flow |

# Technical Implementation Task List: Authentication Service

This document provides a detailed technical roadmap for the implementation of the Authentication Service using Hexagonal Architecture.

## 1. Core Infrastructure and Security Configuration
- [x] Implement `SecurityFilterChain` bean to configure stateless authentication.
  - **Location:** `src/main/java/com/learn/auth/authentication_service/infrastructure/config/SecurityConfig.java`
- [x] Configure `BCryptPasswordEncoder` for secure credential storage.
  - **Location:** `src/main/java/com/learn/auth/authentication_service/infrastructure/config/SecurityConfig.java`
- [x] Implement `JwtService` for token operations.
  - **Location:** `src/main/java/com/learn/auth/authentication_service/infrastructure/security/JwtService.java`
- [x] Implement `JwtAuthenticationFilter` to intercept inbound HTTP requests.
  - **Location:** `src/main/java/com/learn/auth/authentication_service/infrastructure/security/JwtAuthenticationFilter.java`

## 2. Persistence and Domain Ports
- [x] Finalize `UserRepository` with email and provider lookup.
  - **Location:** `src/main/java/com/learn/auth/authentication_service/domain/repository/UserRepository.java`
  - **Required Methods (Must use Native SQL Queries via `@Query(nativeQuery = true)`):**
    * `Optional<User> findByEmail(String email);`
    * `Optional<User> findByProviderAndProviderId(String provider, String providerId);`
    * `boolean existsByEmail(String email);`
- [ ] Implement `RefreshTokenRepository` for session persistence.
  - **Location:** `src/main/java/com/learn/auth/authentication_service/domain/repository/RefreshTokenRepository.java`
  - **Required Methods (Must use Native SQL Queries via `@Query(nativeQuery = true)`):**
    * `Optional<RefreshToken> findByToken(String token);`
    * `void deleteByUser(User user);` (Tip: Use `@Modifying` and `@Transactional` for bulk delete)
- [ ] Implement `OtpCodeRepository` for code verification.
  - **Location:** `src/main/java/com/learn/auth/authentication_service/domain/repository/OtpCodeRepository.java`
  - **Required Methods (Must use Native SQL Queries via `@Query(nativeQuery = true)`):**
    * `Optional<OtpCode> findByEmailAndCodeAndType(String email, String code, String type);`
    * `void deleteByEmailAndType(String email, String type);` (Tip: Use `@Modifying` and `@Transactional` for delete)

## 3. Local Authentication and Login Feature
- [ ] Create `AuthService` to handle core authentication logic.
  - **Location:** `src/main/java/com/learn/auth/authentication_service/application/service/AuthService.java`
- [ ] Define `LoginRequest` and `AuthResponse` DTOs.
  - **Locations:** 
    - `src/main/java/com/learn/auth/authentication_service/application/dto/LoginRequest.java`
    - `src/main/java/com/learn/auth/authentication_service/application/dto/AuthResponse.java`
- [ ] Develop `AuthController` with `POST /api/v1/auth/login`.
  - **Location:** `src/main/java/com/learn/auth/authentication_service/web/controller/AuthController.java`

## 4. OAuth2 Integration (Google and GitHub)
- [ ] Implement `CustomOAuth2UserService` for user provisioning.
  - **Location:** `src/main/java/com/learn/auth/authentication_service/infrastructure/security/CustomOAuth2UserService.java`
- [ ] Implement `OAuth2AuthenticationSuccessHandler` for JWT issuance.
  - **Location:** `src/main/java/com/learn/auth/authentication_service/infrastructure/security/OAuth2AuthenticationSuccessHandler.java`

## 5. Refresh Token Rotation Logic
- [ ] Implement rotation and replay detection logic in `AuthService`.
  - **Location:** `src/main/java/com/learn/auth/authentication_service/application/service/AuthService.java`
- [ ] Develop `POST /api/v1/auth/refresh` endpoint.
  - **Location:** `src/main/java/com/learn/auth/authentication_service/web/controller/AuthController.java`

## 6. Email OTP Verification via Resend.dev
- [ ] Define `EmailPort` interface for outbound notifications.
  - **Location:** `src/main/java/com/learn/auth/authentication_service/domain/repository/EmailPort.java`
- [ ] Create `ResendAdapter` to interface with Resend API.
  - **Location:** `src/main/java/com/learn/auth/authentication_service/infrastructure/external/ResendAdapter.java`
- [ ] Implement `RegistrationService` for account creation and OTP dispatch.
  - **Location:** `src/main/java/com/learn/auth/authentication_service/application/service/RegistrationService.java`
- [ ] Develop `POST /api/v1/auth/register` and `POST /api/v1/auth/verify-otp`.
  - **Location:** `src/main/java/com/learn/auth/authentication_service/web/controller/AuthController.java`

## 7. Quality Assurance and Validation
- [ ] Implement integration tests using Testcontainers.
  - **Location:** `src/test/java/com/learn/auth/authentication_service/AuthIntegrationTests.java`
- [ ] Perform security audit for JWT and Refresh Token policies.

## 8. JWT Blacklisting (Redis)
- [x] Configure Redis container in Docker Compose and Spring dependencies.
- [x] Implement `TokenBlacklistService` to store blacklisted tokens with TTL.
  - **Location:** `src/main/java/com/learn/auth/authentication_service/infrastructure/security/TokenBlacklistService.java`
- [x] Integrate blacklist validation check into `JwtAuthenticationFilter`.
  - **Location:** `src/main/java/com/learn/auth/authentication_service/infrastructure/security/JwtAuthenticationFilter.java`
- [ ] Develop `POST /api/v1/auth/logout` endpoint to blacklist current token.
  - **Location:** `src/main/java/com/learn/auth/authentication_service/web/controller/AuthController.java`

## 9. Industry-Standard Logging Setup
- [ ] Configure environment-based logging (human-readable for dev, JSON structured logging for prod).
  - **Locations:** `src/main/resources/application.yaml`, `src/main/resources/application-dev.yaml`
  - **Reference Format:**
    * **Development (Console / Human Readable):**
      ```text
      2026-06-17 15:46:19.123 [INFO ] [http-nio-8080-exec-1] [correlation-id: 9a8b7c6d] c.l.a.a.i.s.JwtAuthenticationFilter : Token validated successfully
      ```
    * **Production (JSON Structured):**
      ```json
      {
        "@timestamp": "2026-06-17T15:46:19.123Z",
        "level": "INFO",
        "thread": "http-nio-8080-exec-1",
        "logger": "com.learn.auth.authentication_service.infrastructure.security.JwtAuthenticationFilter",
        "message": "Token validated successfully",
        "mdc": {
          "correlation-id": "9a8b7c6d"
        }
      }
      ```
- [ ] Implement `RequestCorrelationFilter` using MDC (Mapped Diagnostic Context) to trace requests with unique IDs.
  - **Location:** `src/main/java/com/learn/auth/authentication_service/infrastructure/security/RequestCorrelationFilter.java`
- [ ] Create custom logback configuration (`logback-spring.xml`) for advanced log formatting and file rolling policies.
  - **Location:** `src/main/resources/logback-spring.xml`
- [ ] Implement Request/Response interception logging for all inbound REST endpoints.
  - **Location:** `src/main/java/com/learn/auth/authentication_service/web/filter/RequestLoggingFilter.java`

## 10. API Response Standardization and Global Exception Handling
- [ ] Define standardized `ApiResponse<T>` wrapper class for both success and error responses.
  - **Location:** `src/main/java/com/learn/auth/authentication_service/application/dto/ApiResponse.java`
  - **Reference Format:**
    * **Success Response (`success: true`):**
      ```json
      {
        "success": true,
        "message": "Operation completed successfully",
        "data": { ... },
        "errors": null,
        "timestamp": "2026-06-17T15:42:13Z",
        "path": "/api/v1/auth/login"
      }
      ```
    * **General Error Response (`success: false`):**
      ```json
      {
        "success": false,
        "message": "Error description message",
        "data": null,
        "errors": null,
        "timestamp": "2026-06-17T15:43:00Z",
        "path": "/api/v1/auth/login"
      }
      ```
    * **Validation Error Response (`success: false`):**
      ```json
      {
        "success": false,
        "message": "Validation failed",
        "data": null,
        "errors": {
          "fieldName": "validation error message"
        },
        "timestamp": "2026-06-17T15:44:10Z",
        "path": "/api/v1/auth/register"
      }
      ```
- [ ] Create domain-specific custom exceptions (e.g., `BaseException`, `AuthenticationException`, `UserAlreadyExistsException`).
  - **Location:** `src/main/java/com/learn/auth/authentication_service/domain/exception/`
- [ ] Implement `GlobalExceptionHandler` using `@RestControllerAdvice` to translate all exceptions into the standardized error format.
  - **Location:** `src/main/java/com/learn/auth/authentication_service/web/exception/GlobalExceptionHandler.java`
- [ ] Refactor existing controller endpoints to utilize the new `ApiResponse` wrapper.
  - **Location:** `src/main/java/com/learn/auth/authentication_service/web/controller/`

# Technical Implementation Task List: Authentication Service

This document provides a detailed technical roadmap for the implementation of the Authentication Service using Hexagonal Architecture.

## 1. Core Infrastructure and Security Configuration
- [ ] Implement `SecurityFilterChain` bean to configure stateless authentication.
  - **Location:** `src/main/java/com/learn/auth/authentication_service/infrastructure/config/SecurityConfig.java`
- [ ] Configure `BCryptPasswordEncoder` for secure credential storage.
  - **Location:** `src/main/java/com/learn/auth/authentication_service/infrastructure/config/SecurityConfig.java`
- [ ] Implement `JwtService` for token operations.
  - **Location:** `src/main/java/com/learn/auth/authentication_service/infrastructure/security/JwtService.java`
- [ ] Implement `JwtAuthenticationFilter` to intercept inbound HTTP requests.
  - **Location:** `src/main/java/com/learn/auth/authentication_service/infrastructure/security/JwtAuthenticationFilter.java`

## 2. Persistence and Domain Ports
- [ ] Finalize `UserRepository` with email and provider lookup.
  - **Location:** `src/main/java/com/learn/auth/authentication_service/domain/repository/UserRepository.java`
- [ ] Implement `RefreshTokenRepository` for session persistence.
  - **Location:** `src/main/java/com/learn/auth/authentication_service/domain/repository/RefreshTokenRepository.java`
- [ ] Implement `OtpCodeRepository` for code verification.
  - **Location:** `src/main/java/com/learn/auth/authentication_service/domain/repository/OtpCodeRepository.java`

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

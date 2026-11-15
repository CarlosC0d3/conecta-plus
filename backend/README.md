# Conecta+ API

Java 17, Spring Boot, Spring Security, Hibernate/JPA, and PostgreSQL.

## Local setup

1. Start PostgreSQL with Docker Compose from the repository root:

   ```powershell
   docker compose -f database/compose.yaml up -d
   ```

2. Set a private JWT signing key in PowerShell (do not commit it):

   ```powershell
   $env:JWT_SECRET = [Convert]::ToBase64String([Security.Cryptography.RandomNumberGenerator]::GetBytes(32))
   ```

3. For a free local AI, install Ollama and download the model:

   ```powershell
   winget install Ollama.Ollama
   ollama pull llama3.2:3b
   ```

   Ollama runs locally at `http://localhost:11434`; no API key or billing is required.

   Alternatively, configure an OpenAI-compatible provider key in the same PowerShell session:

   ```powershell
   $env:MATCH_AI_API_KEY = "your-provider-key"
   ```

   Optional settings are `MATCH_AI_ENDPOINT` (defaults to local Ollama), `MATCH_AI_MODEL` (defaults to `llama3.2:3b`), `DATABASE_URL`, `DB_USERNAME`, and `DB_PASSWORD`.

4. Start the API using the Gradle wrapper already included with the Flutter project:

   ```powershell
   .\mobile\conecta_mobile\android\gradlew.bat -p backend bootRun
   ```

The development database schema is managed by Hibernate (`ddl-auto: update`). Do not use that setting for production migrations.

## Flutter mobile

From `mobile/conecta_mobile`, run the app after starting the API:

```powershell
flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:8080/api
```

The Android emulator uses `http://10.0.2.2:8080/api` by default. For a physical phone, pass the computer's reachable LAN address, for example `--dart-define=API_BASE_URL=http://192.168.1.20:8080/api`, and allow port 8080 through the development firewall. Debug Android builds permit local HTTP; release builds should use HTTPS.

## API

Authenticated endpoints require `Authorization: Bearer <token>`:

| Method | Path | Purpose |
| --- | --- | --- |
| `POST` | `/api/auth/register` | Create account/profile; limited to age 50+ and Sergipe |
| `POST` | `/api/auth/login` | Authenticate and issue JWT |
| `GET` | `/api/auth/me` | Read the current profile |
| `GET`, `PUT` | `/api/profile` | Read or update skills, needs, interests, and preferences |
| `GET` | `/api/matches` | Get AI-ranked, explainable suggestions; does not create connections |
| `GET`, `POST` | `/api/connections` | List or request connections |
| `PATCH` | `/api/connections/{id}` | Accept or reject an incoming request |
| `GET`, `POST` | `/api/connections/{id}/messages` | Read/send messages after acceptance |
| `GET` | `/api/notifications` | List in-app notifications |
| `PATCH` | `/api/notifications/{id}/read` | Mark a notification as read |
| `POST` | `/api/reviews` | Rate an accepted connection |

The AI sends profile skills, needs, interests, connection intent, and city to the configured provider. It returns a compatibility score and short explanation; users choose whether to connect. Without `MATCH_AI_API_KEY`, `/api/matches` responds with HTTP 503 rather than fabricating suggestions.

## Tests

```powershell
.\mobile\conecta_mobile\android\gradlew.bat -p backend test
```
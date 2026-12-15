# Environment variables

The deployment variable names (`.env.example`) map to settings (`EnvironmentVariables`); an empty value counts as unset.
`Section__Key` variables (for example `Http__RateLimitPerIp`) override any other key.
Validation messages are stable (`DATABASE_URL is required`, …). Back to [Config](README.md).

| Variable | Key | Notes |
|---|---|---|
| `APP_ENV` | `App:Environment` | dev, test, staging, prod; test mounts `/__test/*` |
| `ADMIN_CORS_ORIGIN` | `App:AdminCorsOrigin` | one origin or a comma-separated list, each `http(s)://host[:port]` without a path |
| `DATA_ENCRYPTION_KEY` | `App:DataEncryptionKey` | secret, 32 bytes base64 (AES-256-GCM) |
| `DATA_ENCRYPTION_PREVIOUS_KEYS` | `App:DataEncryptionPreviousKeys` | secret; earlier data keys, comma-separated, newest first, original key last ([rotation](../../../docs/runbooks/rotate-data-key.md)) |
| `ADMIN_PASSWORD` | — | read only by `migrate create-admin`; secret |
| `SEED_ADMIN_PASSWORD` | `App:SeedAdminPassword` | secret |
| `LOG_LEVEL` | `Logging:Level` | debug, info, warn, error |
| `HTTP_ADDR`, `METRICS_ADDR` | `Http:Address`, `Http:MetricsAddress` | Go `host:port` form |
| `DATABASE_URL` | `Database:Url` | `postgres://` URL with pgxpool pool parameters |
| `REDIS_URL` | `Redis:Url` | `redis://` or `rediss://` |
| `S3_ENDPOINT`, `S3_PUBLIC_ENDPOINT`, `S3_REGION`, `S3_ACCESS_KEY`, `S3_SECRET_KEY`, `S3_BUCKET_PRIVATE`, `S3_BUCKET_PUBLIC`, `S3_ENSURE_ENCRYPTION`, `S3_PUBLIC_BASE_URL`, `S3_PUBLIC_READ_POLICY` | `Storage:*` | keys are secrets; `S3_ENSURE_ENCRYPTION=false` skips PutBucketEncryption (R2); `S3_PUBLIC_BASE_URL` is where devices read catalog icons (a CDN, or empty for `S3_PUBLIC_ENDPOINT/S3_BUCKET_PUBLIC`); `S3_PUBLIC_READ_POLICY=false` skips the icon-folder bucket policy (R2, ADR-0039) |
| `JWT_SIGNING_KEY`, `JWT_KEY_ID`, `JWT_PREVIOUS_PUBLIC_KEYS` | `Jwt:*` | seed is a secret |
| `SMS_ADAPTER`, `SSLWIRELESS_API_TOKEN`, `SSLWIRELESS_SID` | `Sms:*` | console or sslwireless |
| `SMS_VERIFICATION_ENABLED` | `Sms:VerificationEnabled` | default `true`; `false` sends no SMS and accepts `SMS_FIXED_CODE` for every phone code (rate limits, lockouts and bans still apply), lets `APP_ENV=prod` start without sslwireless credentials, and logs a start-up warning ([ADR-0036](../../../docs/adr/0036-mvp-launch-defaults.md)) |
| `SMS_FIXED_CODE` | `Sms:FixedCode` | default `123456`; exactly 6 ASCII digits (`SMS_FIXED_CODE must be 6 digits`); used only while verification is off |
| `PUSH_ADAPTER`, `FCM_CREDENTIALS_FILE`, `FCM_CREDENTIALS_JSON` | `Push:*` | log or fcm; with fcm set the file path or the JSON (raw or base64), the file wins |
| `LIVEKIT_URL`, `LIVEKIT_API_KEY`, `LIVEKIT_API_SECRET` | `Calls:*` | the LiveKit server for in-app calls (ADR-0053); staging and prod need `wss://` and a secret of 32+ characters |
| `MIGRATE_ON_START` | `Database:MigrateOnStart` | default `false`. `true` makes the API apply pending migrations (`StartupMigrations`, same lock as `migrate up`) before it serves and log `database migrations applied at start`, for a host with no pre-deploy command such as Render's free plan |
| `SEED_ON_START` | `Database:SeedOnStart` | default `false`. `true` makes the API run `ReferenceSeed` after the start-up migrations: the catalog with its service paintings stored as icons, and the artwork, only when the files' fingerprint differs from `catalog.seed_state`; it logs `reference seed at start: loaded` or `unchanged` ([ADR-0056](../../../docs/adr/0056-reference-seed-at-start.md)) |
| `JOBS_IN_API` | `Jobs:RunInApi` | default `false`: only the worker runs the outbox relay and the jobs. `true` makes the API register the same services (`AddBackgroundJobsInApi` → `AddBackgroundJobs`) for a deployment with no worker; the API then logs `background jobs: in api` at start ([ADR-0036](../../../docs/adr/0036-mvp-launch-defaults.md) §14) |
| `PAO_HOME` | — | folder holding `config/`, `Logs/`, `database/changes/` (default: the backend folder or the binaries' folder) |

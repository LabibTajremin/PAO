# Configuration

Each concern has one file in `config/`, bound to a typed options class
(`src/PAO.Infrastructure/Configuration/Options.cs`) and validated at start
(`ConfigValidator`). Files hold defaults only; secrets come from the environment, either as
`Section__Key` or through the deployment variable names listed in [variables](variables.md).

| File | Section | Keys |
|---|---|---|
| `app.json` | `App` | `Environment`, `AdminCorsOrigin`, `DataEncryptionKey`, `DataEncryptionPreviousKeys`, `SeedAdminPassword` |
| `database.json` | `Database` | `Url` |
| `http.json` | `Http` | `Address`, `MetricsAddress`, `MaxBodyBytes`, `RateLimitPerUser`, `RateLimitPerIp`, `RateLimitWindowSeconds` |
| `jobs.json` | `Jobs` | `OutboxRelayIntervalMs`, `OutboxRetentionDays`, `RunInApi` |
| `jwt.json` | `Jwt` | `KeyId`, `SigningKey`, `PreviousPublicKeys`, `AccessTokenTtlSeconds` |
| `logging.json` | `Logging` | `Level`, `Directory`, `WriteFiles` |
| `push.json` | `Push` | `Adapter`, `FcmCredentialsFile`, `FcmCredentialsJson` |
| `calls.json` | `Calls` | `Url`, `ApiKey`, `ApiSecret`, `TokenMinutes` (ADR-0053; the checked-in values are LiveKit's public `--dev` pair) |
| `redis.json` | `Redis` | `Url` |
| `sms.json` | `Sms` | `Adapter`, `SslWirelessEndpoint`, `SslWirelessApiToken`, `SslWirelessSid`, `TimeoutSeconds`, `VerificationEnabled`, `FixedCode` |
| `smtp.json` | `Smtp` | `Host`, `Port`, `UseTls`, `From`, `Username`, `Password` |
| `storage.json` | `Storage` | `Endpoint`, `PublicEndpoint`, `Region`, `AccessKey`, `SecretKey`, `BucketPrivate`, `BucketPublic`, `EnsureEncryption`, `PublicBaseUrl`, `PublicReadPolicy` |

## SMS verification switch

`Sms:VerificationEnabled` (`SMS_VERIFICATION_ENABLED`, default `true`) turns phone-code
texting off for a launch without an SMS provider. While it is `false`, `POST
/v1/auth/otp/request` (and the other code requests) still checks the ban list and the
rate limits and stores a code, but the code is `Sms:FixedCode` (`SMS_FIXED_CODE`, default
`123456`) and no SMS adapter is called; verify then accepts only that code, with the usual
attempts, lockout and expiry. `ConfigValidator` lets production start without sslwireless
credentials in this mode, and every host logs `SMS verification is OFF` at start. Set it
back to `true` with a real `SMS_ADAPTER` once one is contracted
([ADR-0036](../../../docs/adr/0036-mvp-launch-defaults.md)).

## Background jobs in the API

`Jobs:RunInApi` (`JOBS_IN_API`, default `false`) is for a deployment that runs only the API
service, such as the MVP on Render's free plan. When `true`, the API host also registers
what the worker registers, through the same `AddBackgroundJobs` method
(`AddBackgroundJobsInApi` in `src/PAO.Core/Registration`): the event bus with every area's
subscribers, the outbox relay and the scheduler with every job. They start after the
start-up checks and stop with the API. `/readyz` does not depend on them. Every host logs
`background jobs: in api` or `background jobs: in worker` at start. Run either the worker
or `JOBS_IN_API=true`, not both; overlapping is safe but doubles the polling
([events and jobs](../Architecture/events-and-jobs.md#running-the-jobs-in-the-api),
[ADR-0036](../../../docs/adr/0036-mvp-launch-defaults.md) §14).

## Local settings file (`appsettings.Local.json`)

For running the hosts straight from a checkout (`dotnet run`, an IDE) without exporting
variables, copy the example next to `config/`:

```sh
cp Backend/appsettings.Local.example.json Backend/appsettings.Local.json
```

The example holds every required setting with demo values that match the local compose
stack (`./pao up`): Postgres `pao:pao@localhost:5432/pao`, Redis on `6379`, MinIO on
`9000` with `pao-local` / `change-me-local-only`, the console SMS and log push adapters,
and a public dummy key for both `Jwt:SigningKey` and `App:DataEncryptionKey`.

- **Load order:** `config/*.json`, then `appsettings.Local.json`, then `Section__Key`
  environment variables, then the variable names in [variables](variables.md). The
  environment still wins.
- **Never in shared environments:** when `APP_ENV` (or `App__Environment`) is `staging`
  or `prod`, the file is ignored even if present. A deployment with a missing secret
  then fails at start instead of running on the public demo keys.
- **Not committed:** `Backend/appsettings.Local.json` is git-ignored. The example is
  covered by a unit test that binds and validates it.
- **Demo admins:** `SeedAdminPassword` is `demo-admin-password`; `migrate seed` uses it
  to create the demo admin users in `dev`.

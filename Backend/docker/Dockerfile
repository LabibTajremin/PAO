# syntax=docker/dockerfile:1.7
# One image, three entry points (/app/api, /app/worker, /app/migrate); infra/docker-compose.yml
# builds the api, worker and migrate services from it.
# Build from Backend/: docker build -f docker/Dockerfile .

FROM mcr.microsoft.com/dotnet/sdk:10.0 AS build
WORKDIR /src
COPY global.json Directory.Build.props Directory.Packages.props .editorconfig ./
COPY src ./src
# An optional extra CA bundle (build secret "extra_ca") lets restores work behind a
# TLS-intercepting proxy; it never reaches the final image.
RUN --mount=type=secret,id=extra_ca,required=false \
    if [ -s /run/secrets/extra_ca ]; then \
      cp /run/secrets/extra_ca /usr/local/share/ca-certificates/extra.crt && update-ca-certificates; \
    fi; \
    for p in PAO.Core PAO.Worker PAO.Migrator; do \
      dotnet publish "src/$p/$p.csproj" -c Release -o /out --no-self-contained -p:UseAppHost=false || exit 1; \
    done

FROM mcr.microsoft.com/dotnet/aspnet:10.0
ENV PAO_HOME=/app DOTNET_CLI_TELEMETRY_OPTOUT=1
# The base image lags Ubuntu's security fixes by days; take them at build time so the
# image scan does not fail between Microsoft's republishes.
# Ubuntu's mirrors briefly serve mismatched indexes while they sync, so the update is
# retried for a few minutes before the build is failed.
RUN n=0; until apt-get update -o Acquire::Retries=3; do \
      n=$((n + 1)); [ "$n" -ge 5 ] && exit 1; sleep $((n * 20)); \
    done \
    && apt-get upgrade -y --no-install-recommends \
    # The service never logs in or edits accounts (the base image ships the app user), so
    # shadow-utils is only attack surface; CVE-2026-150246 in it has no Ubuntu fix yet.
    && apt-get purge -y --allow-remove-essential login passwd \
    && rm -rf /var/lib/apt/lists/*
WORKDIR /app
COPY --from=build /out ./
COPY config ./config
COPY database ./database
COPY --chmod=755 docker/api docker/worker docker/migrate ./
RUN mkdir -p /app/Logs && chown app /app/Logs
USER app
EXPOSE 8080 9090
ENTRYPOINT ["/app/api"]

# convoy

![Version: 3.7.14](https://img.shields.io/badge/Version-3.7.14-informational?style=flat-square) ![Type: application](https://img.shields.io/badge/Type-application-informational?style=flat-square) ![AppVersion: v26.11.0](https://img.shields.io/badge/AppVersion-v26.11.0-informational?style=flat-square)

Open Source Webhooks Gateway

## Maintainers

| Name | Email | Url |
| ---- | ------ | --- |
| Convoy Engineering Team | <engineering@getconvoy.io> | <https://getconvoy.io> |

## Requirements

| Repository | Name | Version |
|------------|------|---------|
|  | agent | 3.7.14 |
|  | server | 3.7.14 |
| oci://registry-1.docker.io/bitnamicharts | postgresql | 12.5.6 |
| oci://registry-1.docker.io/bitnamicharts | redis | 17.11.3 |

## Installation

### Add the Helm repository

```bash
helm repo add convoy https://frain-dev.github.io/helm-charts
helm repo update
```

### Install the chart

```bash
helm install convoy convoy/convoy
```

### Install with custom values

```bash
helm install convoy convoy/convoy --values values.yaml
```

### Install from local chart

```bash
helm install convoy .
```

## Convoy image version

The chart ships a default Convoy image for both server and agent. To pin a
different version, set `server.image.tag` and `agent.image.tag` explicitly.
Changing just `global.convoy.tag` in an override file does not replace the
component tags. Before upgrading, review any explicit pins or copied defaults
from your current values file; those values can keep the old image in use.

## Retention

Set `global.convoy.retention_enabled: false` to disable retention on both
server and agent. An explicit `server.env.retention.enabled` or
`agent.env.retention.enabled` overrides the global value for that component.
Retention stays enabled if neither value is set.

On upgrades, omit those component keys if you want the global setting to
apply. A copied old defaults file or `--reuse-values` can carry forward
component-level `enabled: true`; use `--reset-values` with your reviewed
override file if you intend to drop inherited values.

## Object Storage

Convoy supports `s3`, `on_prem`, and `azure_blob` storage backends, selected via
`server.env.storage.type` (and `agent.env.storage.type`).

### Using a Kubernetes Secret for credentials

For both S3 and Azure Blob you can keep credentials out of your values by referencing
an existing Kubernetes Secret. Note that **the key name inside the Secret differs by
backend** — they are intentionally not symmetric:

| Backend | Values field | Required key inside the Secret |
| --- | --- | --- |
| S3 | `storage.s3.secret` | `secretKey` |
| Azure Blob | `storage.azure_blob.secret` | `accountKey` |

Example Azure Blob secret:

```bash
kubectl create secret generic convoy-azure-storage \
  --from-literal=accountKey='<your-azure-account-key>'
```

```yaml
server:
  env:
    storage:
      enabled: true
      type: azure_blob
      azure_blob:
        account_name: myaccount
        container_name: convoy-archive
        secret: convoy-azure-storage   # must contain key "accountKey"
```

> **Upgrade note (Azure Blob):** Earlier deployments enabled Azure Blob through the
> `extraEnvs` workaround and typically created their Secret with the key `account_key`.
> The native `storage.azure_blob.secret` integration reads the key as **`accountKey`**
> (camelCase). If you are migrating off `extraEnvs`, recreate the Secret with the
> `accountKey` key, otherwise the account key will not be injected.

## Values

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| agent.app.replicaCount | int | `1` |  |
| agent.app.resources | object | `{}` |  |
| agent.autoscaling.behavior.scaleDown.policies[0].periodSeconds | int | `60` |  |
| agent.autoscaling.behavior.scaleDown.policies[0].type | string | `"Percent"` |  |
| agent.autoscaling.behavior.scaleDown.policies[0].value | int | `50` |  |
| agent.autoscaling.behavior.scaleDown.policies[1].periodSeconds | int | `60` |  |
| agent.autoscaling.behavior.scaleDown.policies[1].type | string | `"Pods"` |  |
| agent.autoscaling.behavior.scaleDown.policies[1].value | int | `2` |  |
| agent.autoscaling.behavior.scaleDown.selectPolicy | string | `"Min"` |  |
| agent.autoscaling.behavior.scaleDown.stabilizationWindowSeconds | int | `300` |  |
| agent.autoscaling.behavior.scaleUp.policies[0].periodSeconds | int | `60` |  |
| agent.autoscaling.behavior.scaleUp.policies[0].type | string | `"Percent"` |  |
| agent.autoscaling.behavior.scaleUp.policies[0].value | int | `100` |  |
| agent.autoscaling.behavior.scaleUp.policies[1].periodSeconds | int | `60` |  |
| agent.autoscaling.behavior.scaleUp.policies[1].type | string | `"Pods"` |  |
| agent.autoscaling.behavior.scaleUp.policies[1].value | int | `2` |  |
| agent.autoscaling.behavior.scaleUp.selectPolicy | string | `"Max"` |  |
| agent.autoscaling.behavior.scaleUp.stabilizationWindowSeconds | int | `0` |  |
| agent.autoscaling.enabled | bool | `false` | Enable autoscaling for the agent |
| agent.autoscaling.maxReplicas | int | `10` |  |
| agent.autoscaling.minReplicas | int | `2` |  |
| agent.autoscaling.targetCPUUtilizationPercentage | int | `80` |  |
| agent.autoscaling.targetMemoryUtilizationPercentage | int | `80` |  |
| agent.enabled | bool | `true` | Enable the agent component |
| agent.env.analytics_enabled | bool | `true` |  |
| agent.env.auth.jwt.enabled | bool | `true` |  |
| agent.env.auth.jwt.refresh_secret | string | `"convoy-refresh-secret"` |  |
| agent.env.auth.jwt.secret | string | `"convoy-secret"` |  |
| agent.env.consumer_pool_size | int | `100` |  |
| agent.env.dispatcher.allow_list[0] | string | `"0.0.0.0/0"` |  |
| agent.env.dispatcher.deny_list[0] | string | `"127.0.0.1/8"` |  |
| agent.env.dispatcher.deny_list[1] | string | `"169.254.169.254/32"` |  |
| agent.env.dispatcher.insecure_skip_verify | bool | `false` |  |
| agent.env.enable_feature_flag | list | `[]` |  |
| agent.env.enable_profiling | bool | `false` |  |
| agent.env.environment | string | `"oss"` |  |
| agent.env.instance_ingest_rate | int | `100` |  |
| agent.env.license_key | string | `""` |  |
| agent.env.log_level | string | `"error"` |  |
| agent.env.max_retry_seconds | int | `7200` |  |
| agent.env.metrics.enabled | bool | `false` |  |
| agent.env.metrics.metrics_backend | string | `"prometheus"` |  |
| agent.env.metrics.prometheus_metrics.sample_time | int | `5` |  |
| agent.env.proxy | string | `""` |  |
| agent.env.pyroscope.enabled | bool | `false` |  |
| agent.env.pyroscope.password | string | `""` |  |
| agent.env.pyroscope.profile_id | string | `""` |  |
| agent.env.pyroscope.url | string | `""` |  |
| agent.env.pyroscope.username | string | `""` |  |
| agent.env.retention | object | `{}` | Optional retention overrides. Set enabled here to override the global setting. |
| agent.env.retention.period | string | | Keep window for partition drop (omit for app default `720h`; deprecated alias `env.retention_policy.policy`) |
| agent.env.webhook_archiving.enabled | bool | | Gate cold-storage archive/export (omit for app default `false`; deprecated alias `env.retention_policy.enabled`) |
| agent.env.sign_up_enabled | bool | `false` |  |
| agent.env.smtp.enabled | bool | `false` |  |
| agent.env.smtp.from | string | `""` |  |
| agent.env.smtp.password | string | `""` | Ignored in case of secret parameter with non-empty value |
| agent.env.smtp.port | int | `0` |  |
| agent.env.smtp.provider | string | `""` |  |
| agent.env.smtp.reply_to | string | `""` |  |
| agent.env.smtp.secret | string | `""` | If this secret parameter is not empty, password value will be ignored. The password in the secret should be in the 'password' key |
| agent.env.smtp.ssl | bool | `false` |  |
| agent.env.smtp.url | string | `""` |  |
| agent.env.smtp.username | string | `""` |  |
| agent.env.storage.azure_blob.account_key | string | `""` | Ignored in case of secret parameter with non-empty value |
| agent.env.storage.azure_blob.account_name | string | `""` |  |
| agent.env.storage.azure_blob.container_name | string | `""` |  |
| agent.env.storage.azure_blob.endpoint | string | `""` |  |
| agent.env.storage.azure_blob.prefix | string | `""` |  |
| agent.env.storage.azure_blob.secret | string | `""` | If this secret parameter is not empty, account_key value will be ignored. The account key should be in the 'accountKey' key |
| agent.env.storage.enabled | bool | `false` |  |
| agent.env.storage.on_prem.path | string | `""` |  |
| agent.env.storage.s3.accessKey | string | `""` |  |
| agent.env.storage.s3.bucket | string | `""` |  |
| agent.env.storage.s3.endpoint | string | `""` |  |
| agent.env.storage.s3.prefix | string | `""` |  |
| agent.env.storage.s3.region | string | `""` |  |
| agent.env.storage.s3.secret | string | `""` | If this secret parameter is not empty, secretKey value will be ignored. The password in the secret should be in the 'secretKey' key |
| agent.env.storage.s3.secretKey | string | `""` | Ignored in case of secret parameter with non-empty value |
| agent.env.storage.s3.session_token | string | `""` |  |
| agent.env.storage.type | string | `""` |  |
| agent.env.worker_execution_mode | string | `"default"` |  |
| agent.image.pullPolicy | string | `"IfNotPresent"` | Pull policy for the agent image |
| agent.image.repository | string | `"getconvoy/convoy"` | Repository to be used by the agent. The latest tag is used by default |
| agent.podDisruptionBudget | object | `{}` |  |
| agent.securityContext | object | `{}` |  |
| agent.service.port | int | `80` | Port for the agent service |
| agent.service.type | string | `"ClusterIP"` | Type of service for the agent |
| global.convoy.api_version | string | `"2024-01-01"` | API version |
| global.convoy.cacert_content | string | `""` | Dispatcher CA Certificate content. If provided, a secret will be created with this content |
| global.convoy.cacert_secret_name | string | `""` | Dispatcher CA Certificate configuration. If provided, it will use the content of the secret |
| global.convoy.db_max_open_conn | int | `100` | Connections each Convoy process may open to Postgres. This is Convoy's own default, stated here because it needs sizing rather than accepting: multiply it by the number of processes (server, agent, and any ingest or worker) and keep the total comfortably below the database's max_connections, or a rolling restart exhausts them. The Postgres queue makes this sharper, since queue, cache, rate limiter, circuit breaker and lock traffic all move onto this pool. Blank falls back to Convoy's default. |
| global.convoy.enable_usage_analytics | bool | `true` | Enable usage analytics |
| global.convoy.environment | string | `"oss"` | Convoy Environment |
| global.convoy.google_oauth_client_id | string | `""` | Google OAuth Client ID from Google Cloud Console |
| global.convoy.google_oauth_enabled | bool | `false` | Enable Google OAuth SSO for user authentication |
| global.convoy.google_oauth_redirect_url | string | `""` | Google OAuth Redirect URL for callback handling |
| global.convoy.image | string | `"getconvoy/convoy"` | Docker image tags for all convoy components |
| global.convoy.imagePullSecrets | list | `[]` | docker-registry secrets used to pull global.convoy.image. Applied to server and agent pods. |
| global.convoy.jwt_refresh_secret | string | `"convoy-refresh-secret"` | JWT Refresh Secret key |
| global.convoy.jwt_secret | string | `"convoy-secret"` | JWT Secret key |
| global.convoy.jwt_secret_name | string | `""` | Existing Kubernetes Secret name for JWT secrets. Recommended for production. When set, JWT secret values are ignored; the secret must contain 'jwt_secret' and 'jwt_refresh_secret' keys. |
| global.convoy.license_key | string | `""` | License Key |
| global.convoy.license_key_secret_name | string | `""` | If this secret parameter is not empty, the inline license key value will be ignored. The license key should be present in the 'license_key' key of the specified secret. |
| global.convoy.log_level | string | `"error"` | Logger Level for all convoy components |
| global.convoy.otel_auth_header_name | string | `""` | Open Telemetry auth header name |
| global.convoy.otel_auth_header_value | string | `""` | Open Telemetry auth header value |
| global.convoy.otel_collector_url | string | `""` | Open Telemetry collector url |
| global.convoy.otel_insecure_skip_verify | bool | `true` | Open Telemetry insecure skip verify |
| global.convoy.otel_sample_rate | int | `1` | Open Telemetry sample rate |
| global.convoy.portal_realm_enabled | bool | `false` | Enable Portal Realm authentication for enhanced security |
| global.convoy.postgresQueue.batchSize | int | `64` |  |
| global.convoy.postgresQueue.batchWaitMs | int | `2` |  |
| global.convoy.postgresQueue.cacheLocalReadSize | int | `10000` |  |
| global.convoy.postgresQueue.cacheLocalReadTtlMs | int | `1000` |  |
| global.convoy.postgresQueue.claimBatchSize | int | `64` |  |
| global.convoy.postgresQueue.leaseTimeoutSeconds | int | `90` |  |
| global.convoy.postgresQueue.pollIdleMs | int | `5` |  |
| global.convoy.postgresQueue.writeConcurrency | int | `8` |  |
| global.convoy.queue_provider | string | `"redis"` | Queue provider: redis (default) or postgres. Postgres is experimental and needs a paid license plus "postgres-queue" in both server.env.enable_feature_flag and agent.env.enable_feature_flag; rendering fails without it. When postgres, set redis.enabled to false and size Postgres for queue, cache, rate limiter, circuit breaker, and lock traffic in addition to application queries. |
| global.convoy.read_replica_dsn | string | `""` | Database read replica DSN for improved performance |
| global.convoy.retention_enabled | bool | `true` | Gate licensed partition drop on server and agent when env.retention.enabled is unset |
| global.convoy.retention_period | string | | Keep window for partition drop on server and agent when env.retention.period is unset (omit for app default `720h`; deprecated alias `env.retention_policy.policy`) |
| global.convoy.webhook_archiving_enabled | bool | | Gate cold-storage archive/export on server and agent when env.webhook_archiving.enabled is unset (omit for app default `false`; deprecated alias `env.retention_policy.enabled`) |
| global.convoy.sentry_debug | bool | `false` | Sentry debug mode |
| global.convoy.sentry_dsn | string | `""` | Sentry DSN |
| global.convoy.sentry_environment | string | `"oss"` | Sentry environment |
| global.convoy.sentry_sample_rate | float | `1` | Sentry sample rate for error sampling (0.0 to 1.0) |
| global.convoy.tag | string | `"v26.11.0"` | Bundled image tag default; set server.image.tag and agent.image.tag to override |
| global.convoy.tracer_enabled | bool | `false` | Tracing config for all convoy services |
| global.convoy.tracer_type | string | `"otel"` | Tracing provider type |
| global.externalDatabase.database | string | `"convoy"` | Database name for the external database |
| global.externalDatabase.enabled | bool | `true` | Enable an external database; This will use postgresql chart, Change values if you use an external database |
| global.externalDatabase.host | string | `"postgresql"` | Host for the external database |
| global.externalDatabase.options | string | `"sslmode=disable&connect_timeout=30"` | Query params for the external database |
| global.externalDatabase.password | string | `"postgres"` | Password for the external database, ignored in case of secret parameter with non-empty value |
| global.externalDatabase.port | int | `5432` | Port for the external database |
| global.externalDatabase.postgresPassword | string | `"postgres"` | Password for the external database |
| global.externalDatabase.readReplicas | list | `[]` | Read replicas for the external database, as a list of database objects. Convoy decodes this as a JSON array, so a mapping here is rejected. Reading from replicas also needs the "read-replicas" feature flag and a license. |
| global.externalDatabase.secret | string | `""` | If this secret parameter is not empty, the password value will be ignored. The password in the secret should be in the 'password' key |
| global.externalDatabase.username | string | `"postgres"` | Username for the external database |
| global.externalRedis.addresses | string | `""` | redis cluster addresses, if set the other values won't be used |
| global.externalRedis.database | string | `"0"` | Database name for the external redis. |
| global.externalRedis.enabled | bool | `false` | Enable external redis, Enable this if you use an external redis and disable Native redis |
| global.externalRedis.host | string | `"redis-master"` | Host for the external redis |
| global.externalRedis.password | string | `"convoy"` | password for the external redis, ignored in case of secret parameter with non-empty value |
| global.externalRedis.port | string | `"6379"` | Port for the external redis |
| global.externalRedis.scheme | string | `"redis"` | Scheme for the external redis. This can be redis, rediss, redis-socket or redis-sentinel |
| global.externalRedis.secret | string | `""` | If this secret parameter is not empty, password value will be ignored. The password in the secret should be in the 'password' key |
| global.externalRedis.sentinelMasterName | string | `"mymaster"` | Redis Sentinel master name (required when scheme is redis-sentinel) |
| global.externalRedis.sentinelPassword | string | `""` | Redis Sentinel auth password (optional) |
| global.externalRedis.sentinelSecret | string | `""` | Secret containing sentinel password; key: password. If set, sentinelPassword is ignored |
| global.externalRedis.sentinelUsername | string | `""` | Redis Sentinel auth username (optional) |
| global.externalRedis.username | string | `""` | username for the external redis. |
| global.nativeRedis.enabled | bool | `true` | Enable redis; This will use redis chart, Disable if you use an external redis |
| global.nativeRedis.host | string | `"redis-master"` | Host for the redis |
| global.nativeRedis.password | string | `"convoy"` | password for the redis, ignored in case of secret parameter with non-empty value |
| global.nativeRedis.port | int | `6379` | Port for the redis |
| global.nativeRedis.secret | string | `""` | If this secret parameter is not empty, password value will be ignored. The password in the secret should be in the 'password' key |
| server.app.replicaCount | int | `1` |  |
| server.app.resources | object | `{}` |  |
| server.autoscaling.behavior.scaleDown.policies[0].periodSeconds | int | `60` |  |
| server.autoscaling.behavior.scaleDown.policies[0].type | string | `"Percent"` |  |
| server.autoscaling.behavior.scaleDown.policies[0].value | int | `50` |  |
| server.autoscaling.behavior.scaleDown.policies[1].periodSeconds | int | `60` |  |
| server.autoscaling.behavior.scaleDown.policies[1].type | string | `"Pods"` |  |
| server.autoscaling.behavior.scaleDown.policies[1].value | int | `2` |  |
| server.autoscaling.behavior.scaleDown.selectPolicy | string | `"Min"` |  |
| server.autoscaling.behavior.scaleDown.stabilizationWindowSeconds | int | `300` |  |
| server.autoscaling.behavior.scaleUp.policies[0].periodSeconds | int | `60` |  |
| server.autoscaling.behavior.scaleUp.policies[0].type | string | `"Percent"` |  |
| server.autoscaling.behavior.scaleUp.policies[0].value | int | `100` |  |
| server.autoscaling.behavior.scaleUp.policies[1].periodSeconds | int | `60` |  |
| server.autoscaling.behavior.scaleUp.policies[1].type | string | `"Pods"` |  |
| server.autoscaling.behavior.scaleUp.policies[1].value | int | `2` |  |
| server.autoscaling.behavior.scaleUp.selectPolicy | string | `"Max"` |  |
| server.autoscaling.behavior.scaleUp.stabilizationWindowSeconds | int | `0` |  |
| server.autoscaling.enabled | bool | `false` | Enable autoscaling for the server |
| server.autoscaling.maxReplicas | int | `10` |  |
| server.autoscaling.minReplicas | int | `2` |  |
| server.autoscaling.targetCPUUtilizationPercentage | int | `80` |  |
| server.autoscaling.targetMemoryUtilizationPercentage | int | `80` |  |
| server.enabled | bool | `true` | Enable the server component |
| server.env.analytics.enabled | bool | `true` |  |
| server.env.analytics_enabled | bool | `true` |  |
| server.env.api_version | string | `"2024-01-01"` |  |
| server.env.auth.file.basic | object | `{}` |  |
| server.env.auth.file.secret | string | `""` | If this secret parameter is not empty, basic auth inline value will be ignored. The basic auth config should be in the 'basic_auth_config' key |
| server.env.auth.jwt.enabled | bool | `true` |  |
| server.env.auth.jwt.refresh_secret | string | `"convoy-refresh-secret"` |  |
| server.env.auth.jwt.secret | string | `"convoy-secret"` |  |
| server.env.auth.native.enabled | bool | `true` |  |
| server.env.enable_feature_flag | list | `[]` |  |
| server.env.enable_profiling | bool | `false` |  |
| server.env.environment | string | `"oss"` |  |
| server.env.host | string | `""` |  |
| server.env.instance_ingest_rate | int | `100` |  |
| server.env.license_key | string | `""` |  |
| server.env.log_level | string | `"error"` |  |
| server.env.max_response_size | int | `50` | Max response body when ingesting webhooks (might be renamed). Defaults to 50KB |
| server.env.max_retry_seconds | int | `7200` |  |
| server.env.metrics.enabled | bool | `false` |  |
| server.env.metrics.metrics_backend | string | `"prometheus"` |  |
| server.env.metrics.prometheus_metrics.sample_time | int | `5` |  |
| server.env.pyroscope.enabled | bool | `false` |  |
| server.env.pyroscope.password | string | `""` |  |
| server.env.pyroscope.profile_id | string | `""` |  |
| server.env.pyroscope.url | string | `""` |  |
| server.env.pyroscope.username | string | `""` |  |
| server.env.retention | object | `{}` | Optional retention overrides. Set enabled here to override the global setting. |
| server.env.retention.period | string | | Keep window for partition drop (omit for app default `720h`; deprecated alias `env.retention_policy.policy`) |
| server.env.webhook_archiving.enabled | bool | | Gate cold-storage archive/export (omit for app default `false`; deprecated alias `env.retention_policy.enabled`) |
| server.env.root_path | string | `""` | Configure root patth for convoy server e.g. "/convoy" |
| server.env.sign_up_enabled | bool | `false` |  |
| server.env.storage.azure_blob.account_key | string | `""` | Ignored in case of secret parameter with non-empty value |
| server.env.storage.azure_blob.account_name | string | `""` |  |
| server.env.storage.azure_blob.container_name | string | `""` |  |
| server.env.storage.azure_blob.endpoint | string | `""` |  |
| server.env.storage.azure_blob.prefix | string | `""` |  |
| server.env.storage.azure_blob.secret | string | `""` | If this secret parameter is not empty, account_key value will be ignored. The account key should be in the 'accountKey' key |
| server.env.storage.enabled | bool | `false` |  |
| server.env.storage.on_prem.path | string | `""` |  |
| server.env.storage.s3.accessKey | string | `""` |  |
| server.env.storage.s3.bucket | string | `""` |  |
| server.env.storage.s3.endpoint | string | `""` |  |
| server.env.storage.s3.prefix | string | `""` |  |
| server.env.storage.s3.region | string | `""` |  |
| server.env.storage.s3.secret | string | `""` | If this secret parameter is not empty, secretKey value will be ignored. The password in the secret should be in the 'secretKey' key |
| server.env.storage.s3.secretKey | string | `""` | Ignored in case of secret parameter with non-empty value |
| server.env.storage.s3.session_token | string | `""` |  |
| server.env.storage.type | string | `""` |  |
| server.gateway.annotations | object | `{}` | Annotations for the HTTPRoute |
| server.gateway.create | bool | `false` | Whether to create a Gateway resource |
| server.gateway.enabled | bool | `false` | Enable Gateway API for the server |
| server.gateway.hostnames | list | `["test.com"]` | Hostnames for the HTTPRoute |
| server.gateway.parentRefs | list | `[{"name":"convoy-gateway","namespace":"gateway-system"}]` | Parent refs for the HTTPRoute (e.g., the Gateway) |
| server.gateway.rules | list | `[{"matches":[{"path":{"type":"PathPrefix","value":"/"}}]}]` | Rules for the HTTPRoute |
| server.image.pullPolicy | string | `"IfNotPresent"` | Pull policy for the server image |
| server.image.repository | string | `"getconvoy/convoy"` | Repository to be used by the server. The latest tag is used by default |
| server.ingress.annotations | object | `{}` |  |
| server.ingress.enabled | bool | `true` | Enable ingress for the server |
| server.ingress.hosts[0].host | string | `"test.com"` |  |
| server.ingress.hosts[0].http.paths[0].path | string | `"/"` |  |
| server.ingress.hosts[0].http.paths[0].pathType | string | `"Prefix"` |  |
| server.ingress.ingressClassName | string | `""` |  |
| server.ingress.tls[0].hosts[0] | string | `"test.com"` |  |
| server.ingress.tls[0].secretName | string | `"test-tls-secret"` |  |
| server.podDisruptionBudget | object | `{}` |  |
| server.securityContext | object | `{}` | Pod disruption budget    maxUnavailable: 1    minAvailable: 1 |
| server.service.port | int | `80` | Port for the server service |
| server.service.type | string | `"ClusterIP"` | Type of service for the server |

----------------------------------------------
Autogenerated from chart metadata using [helm-docs v1.14.2](https://github.com/norwoodj/helm-docs/releases/v1.14.2)

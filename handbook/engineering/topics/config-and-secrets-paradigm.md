# Configuration and secrets paradigm

This paradigm classifies each configuration or secret value by a few properties of the value itself, then derives where it's stored and how it reaches the code that reads it. Adding a new value should be a lookup, not a fresh judgment call.

## Scope

In scope: values that vary by **environment** (local, dev, staging, prod) or by **collaborator** (a person or their workstation).

Out of scope:

- **Constants** (vary by nothing) belong in code.
- **Per-run choices** (vary by invocation) are one-off env vars or command arguments, e.g. `start --reseed`. If a "preference" really changes from run to run, it's a per-run choice, not config.

File layout, naming, and tooling are decided separately, using this paradigm as input.

## Classifying a value

Answer these in order.

### Can ambient identity replace it?

**Ambient identity** means the execution context already has an identity, and permissions are granted to that identity instead of to a stored credential. Examples:

- CI authenticates to the cloud with OIDC federation (e.g. GitHub Actions to AWS).
- A collaborator authenticates locally with SSO (e.g. `aws sso login`).
- A deployed workload uses its attached role or workload identity (e.g. a Lambda execution role).

If ambient identity works, there's no value to classify or store. Prefer it over any stored credential. Fall back to a secret only where the provider or tool doesn't support it.

### Is it secret?

A value is **secret** if a leak would force you to rotate it: tokens, passwords, private keys.

A **private** value is one you'd rather not publish but wouldn't rotate: email addresses, SSH public keys, bucket names, hostnames. Private values take their classification from repo visibility:

- In a private repo, a private value is non-secret.
- In a public repo, a private value is secret.

<!-- MAINTAINER: There's deliberately no third "private" bucket. Private values collapse into the two existing buckets based on repo visibility. The cost is that making a repo public reclassifies them, which changes how code reads them. That's rare enough to accept in exchange for two buckets instead of three. -->

### What does it vary by?

- **Environment:** the value differs between targeted environments, e.g. a service port or a state bucket name.
- **Collaborator:** the value differs between people or workstations, e.g. a local-only dev preference or a personal API token.

A value can vary by both, e.g. a personal token per environment.

### Who consumes it?

The **consumer** is the process that reads the value: a dev tool or task, a CI job, the deploy tooling, or the deployed runtime. The consumer replaces separate notions of delivery phase and availability.

Classify by the reader, not the producer. If the deploy tooling provisions a secret for the runtime (e.g. it generates a database password and writes it to a secret store), the runtime is the consumer.

## Buckets

| Bucket | Applies to | Stored in | Reaches code via |
| --- | --- | --- | --- |
| Ambient identity | credentials the platform can replace | nowhere; permissions attach to the identity | the platform's credential chain |
| Shared config | non-secret, varies by environment | Git, one file per environment | env vars |
| Local overrides | non-secret, varies by collaborator | Git-ignored file, written by each person, with a checked-in example | env vars |
| Secrets | secret | never in Git as plaintext: a secret manager, an encrypted file, or a Git-ignored file | runtime-read |

Secrets that vary by environment live in that environment's secret store. Secrets that vary by collaborator live in that person's own store, such as a password manager or a Git-ignored local file.

## Channels

- **Env vars** carry non-secret values.
- **Runtime-read** carries secrets: the consumer reads them at runtime from a file or a secret manager. How a file got there (written by hand, materialized from a store, mounted by the platform) is an implementation detail of the source.

Secrets never sit in a long-lived exported environment. When a third-party tool accepts credentials only as env vars, inject them for that one process, e.g. `op run -- pulumi up`, `sops exec-env`, or step-level `env:` in CI.

Expose secrets only to the consumers that read them. Non-secret config can be visible to the whole project.

## Precedence

When the same non-secret key is set in more than one place, later sources win:

1. Shared config
2. Local overrides
3. Per-run values (process env, command arguments)

Validate configuration at startup against a schema, so a missing or malformed value fails on boot, not mid-request.

## Project-level context

Two facts are settled once per project, not per value:

- **Repo visibility** decides how private values are classified.
- **The environment matrix** lists which environments each deployable has, including whether a `local` environment exists. Whether a deployable is an app or a cloud resource, and whether it can run locally, only affect this matrix. They don't change how a value is handled.

## Examples

| Value | Secret? | Varies by | Consumer | Bucket |
| --- | --- | --- | --- | --- |
| Reset and reseed DB on start | no | collaborator | start task | local override, or a per-run argument if chosen per run |
| Service port | no | environment | service | shared config, with a local override if ports collide |
| Notification email | private: per repo | environment | service | shared config (private repo) or secret (public repo) |
| State bucket name | private: per repo | environment | deploy tooling | shared config (private repo) or secret (public repo) |
| Cloud provider API token | yes | environment and collaborator | deploy tooling | ambient identity where supported (e.g. AWS), otherwise secret |
| SSH public key for host admin | private: per repo | environment | deploy tooling, which installs it on the host | shared config (private repo) or secret (public repo) |

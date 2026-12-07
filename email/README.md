# Minimal App Framework (index.js)

This library is a tiny, dependency-free **app framework** built around a single callable entrypoint: `app`.

You build an application by splitting it into two cooperating parts:

- **manifest**: the *portable application logic* (your domain/services, and sub-apps)
- **system**: the *host/medium logic* (the environment the app runs in: HTTP server, browser client, CLI, NativeScript, tests, etc.)

The key idea is that **the same manifest can run unchanged on multiple systems**, and different manifests (sub-apps) can share the same system.

The framework then:

- routes calls to services by name
- manages lifecycle hooks (setup/start)
- supports composition via nested sub-apps (object manifests)
- provides a consistent `process` context for every call

Think of it as a minimalist framework kernel: a portable “service app” you can mount behind HTTP, CLI, queues, tests, or other adapters.

## Table of contents

- [Installation](#installation)
- [Quick start](#quick-start)
- [Core concepts](#core-concepts)
  - [The `manifest`/`system` split (portability)](#the-manifestsystem-split-portability)
  - [Public vs restricted services (string vs symbol)](#public-vs-restricted-services-string-vs-symbol)
  - [Services and handles (`$name` / `$_name`)](#services-and-handles-name--_name)
  - [The `process` object](#the-process-object)
- [Lifecycle](#lifecycle)
  - [`$_setup` (manifest)](#_setup-manifest)
  - [`$_start` (system)](#_start-system)
  - [`$_main` fallback](#_main-fallback)
- [Provider types (what a service can be)](#provider-types-what-a-service-can-be)
  - [Primitive providers](#primitive-providers)
  - [Function providers](#function-providers)
  - [Object providers (sub-apps)](#object-providers-sub-apps)
  - [Class providers (service instances)](#class-providers-service-instances)
- [Priority & resolution rules](#priority--resolution-rules)
- [Memory](#memory)
- [Patterns & practical examples](#patterns--practical-examples)
  - [One manifest, many systems](#one-manifest-many-systems)
  - [Shared system services across sub-apps](#shared-system-services-across-sub-apps)
  - [Namespacing with sub-app manifests](#namespacing-with-sub-app-manifests)
- [API reference (by behavior)](#api-reference-by-behavior)

---

## Installation

This module exports a **started** app function as the default export.

```js
import app from './index.js'

// then call services:
await app('ping')
```

> Note: `index.js` expects `manifest` and `system` to exist in its module scope (as variables passed at the bottom: `} ( manifest, system ) .start ();`).
> In a real project these are usually created/configured in the same module (or injected via bundling). The examples below focus on how the framework dispatches calls.

---

## Quick start

Define services on a manifest using `$serviceName` keys:

```js
const manifest = {
  $ping() { return 'pong' },
  $sum(_process, a, b) { return a + b },
}

// app(...) dispatches to $ping / $sum
await app('ping')        // -> 'pong'
await app('sum', 2, 3)   // -> 5
```

If a service is missing and your manifest defines `$_main`, it becomes a fallback router:

```js
const manifest = {
  $_main(_process, service, ...argv) {
    return { service, argv }
  }
}

await app('unknown', 1, 2)
// -> { service: 'unknown', argv: [1,2] }
```

---

## Core concepts

### The `manifest`/`system` split (portability)

The framework deliberately separates **what the app does** from **where the app runs**.

#### Manifest: application logic (portable)

The **manifest** is the app’s service surface and domain behavior. It should ideally be:

- environment-agnostic (no direct `req/res`, no direct `process.argv`, no DOM assumptions)
- composable (it can contain sub-manifests as nested objects)
- reusable across hosts (web server, web client, CLI, mobile, tests)

A manifest may define:

- public services: `$name`
- restricted/internal hooks: `$_setup`, `$_main`
- nested sub-apps: `$admin: { ... }`

#### System: medium/host logic (environment adapter)

The **system** represents the medium/host environment. It’s where you put things that change depending on where the app is running, for example:

- HTTP server adapter services (read request, write response)
- CLI adapter services (parse argv, print output)
- browser adapter services (render UI, localStorage)
- NativeScript adapter services
- cross-cutting host concerns (logging, metrics, configuration, secrets, clocks)

A system may define:

- shared services: `$log`, `$env`, `$fetch`, ...
- lifecycle hook: `$_start` (run once per system instance)

#### How they work together

When you call `app(service, ...args)`, the framework resolves the provider from either:

- the **system** (host-provided capabilities)
- or the **manifest** (app-provided behavior)

This lets you keep the manifest stable while swapping the system:

- same manifest + **CLI system** ⇒ command-line app
- same manifest + **HTTP system** ⇒ web server
- same manifest + **browser system** ⇒ web client

And sub-apps (nested manifests) inherit the same system, so a whole app tree runs on one host.

---

### Public vs restricted services (string vs symbol)

The framework distinguishes between two classes of services:

- **Public services (strings)**
  - Designed to be externally routable: accept a string like `'sum'` from HTTP params, stdin/argv, JSON, etc., then call `app(service)`.
  - These map to manifest/system properties like `$sum`, `$users`, `$health`.

- **Restricted services (symbols)**
  - Designed to be internal capabilities and lifecycle hooks.
  - These map to properties like `$_setup`, `$_start`, `$_main`, `$_health`.

Note:

- Symbol routing uses `Symbol.for('name')` / `Symbol.keyFor(sym)`, so symbols are not a security boundary by themselves.
- Treat symbol services as “not part of the public surface”, and enforce real authorization at your public entrypoints (HTTP/CLI) as needed.

### Services and handles (`$name` / `$_name`)

Internally, a requested service becomes a property handle:

- `app('users')` → handle: `$users` (public)
- `app(Symbol.for('health'))` → handle: `$_health` (restricted)
- `app(Symbol.for('setup'))` → handle: `$_setup` (restricted lifecycle)
- `app(Symbol.for('start'))` → handle: `$_start` (restricted lifecycle)

So you implement:

```js
const manifest = {
  // public
  $users() { /*...*/ },

  // restricted
  $_setup() { /*...*/ },
}
```

### The `process` object

Each call creates (or extends) a `process` object that contains context:

- `process.app` – the callable app function
- `process.argv` – remaining arguments
- `process.service` – requested service (string or symbol)
- `process.handle` – `$name` / `$_name`
- `process.scope` – where the provider was found (`system` or `manifest`)
- `process.provider` – the resolved provider
- `process.output` – final returned value
- `process.owner` – parent app (when running inside a sub-app)

---

## Lifecycle

`start()` is called automatically by the default export. During start, three lifecycle behaviors are relevant:

1) `$_setup` on the manifest (if defined) — runs once per app instance
2) `$_start` on the system (if defined) — runs once per system object (host-level boot)
3) `$_main` fallback — used at call-time when a requested service is not found

### `$_setup` (manifest)

If your manifest defines `$_setup`, it is invoked during app startup by calling:

```js
await app(Symbol.for('setup'))
```

Use this for app-internal initialization that should travel with the manifest.

### `$_start` (system)

If your system defines `$_start`, it is invoked once (even with many sub-apps) by calling:

```js
await app(Symbol.for('start'))
```

Use this for host initialization (opening server ports, wiring adapters, etc.).

The framework also sets `system[Symbol.for('started')] = true` to prevent double-start.

### `$_main` fallback

When a provider can’t be found, the framework tries `$_main` on the same scope it searched (system-first in the default mode, otherwise manifest-first when `manifest.priority === true`).

`$_main` receives `(process, service, ...argv)` where `service` is the originally requested service.

---

## Provider types (what a service can be)

### Primitive providers

If `$foo` is a `string | number | boolean`, it’s returned directly.

### Function providers

If `$foo` is a function, it is called as:

```js
provider.call(scope, process, ...argv)
```

### Object providers (sub-apps)

If `$foo` is an object, it is treated as a sub-manifest and becomes its own sub-app.

- sub-apps are cached per object identity
- calls are forwarded: `app('admin', 'status')` becomes a call inside the `admin` sub-app

### Class providers (service instances)

If `$service` is a class constructor, the framework can instantiate and register an instance into the current scope, then route into it.

---

## Priority & resolution rules

Resolution chooses between `system` and `manifest`:

- If the requested service is a symbol, it prefers `system` when it has that handle.
- If `manifest.priority !== true`, it also prefers `system` when `system` has that handle.
- Otherwise it uses `manifest` first.

---

## Memory

A `manifest.memory` is ensured to exist and is an instance of a custom `Memory extends Map`.

It only allows storing booleans, numbers, and strings.

---

## Patterns & practical examples

### One manifest, many systems

A single manifest can be hosted by different systems.

```js
// manifest.js (portable)
export const manifest = {
  async $greet(process, name) {
    // logging is a host concern, provided by the system
    await process.app('log', 'greet', name)
    return `Hello ${name}`
  }
}
```

```js
// system-cli.js (CLI host)
export const system = {
  $log(_p, ...msg) { console.log('[cli]', ...msg) },
  $_start() { /* parse argv, init terminal, etc. */ },
}
```

```js
// system-http.js (HTTP host)
export const system = {
  $log(_p, ...msg) { console.log('[http]', ...msg) },
  $_start() { /* start server, bind routes, etc. */ },
}
```

The manifest stays the same; only the system changes.

### Shared system services across sub-apps

Sub-apps inherit the same `system` object through `details.system`, so `$log`, `$env`, `$fetch`, etc. can be shared across the whole app tree.

### Namespacing with sub-app manifests

Nested objects in the manifest naturally create a namespaced API.

---

## API reference (by behavior)

### `app(service?, ...argv)`

- `service` can be a string (public) or symbol (restricted)
- returns the provider output, or `undefined` when called with no service and no `$_main`

### Manifest keys you can define

- `$name`: public service (string-routed)
- `$_setup`: restricted setup hook (portable init)
- `$_main`: restricted fallback router
- `priority: true`: prefer manifest over system during resolution

### System keys you can define

- `$name`: public shared service (host capabilities)
- `$_start`: restricted start hook (host/medium boot)

---

## License

Not specified in the repository. Add a LICENSE file if you plan to publish.

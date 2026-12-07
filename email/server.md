# `server.js` documentation

## Table of contents

- [Exported behavior](#exported-behavior)
- [Core concepts](#core-concepts)
  - [1) `manifest`](#1-manifest)
  - [2) `system`](#2-system)
  - [3) `app(...)`](#3-app)
- [Class API](#class-api)
  - [`new Server(manifest?, details?)`](#new-servermanifest-details)
  - [`await server.start()`](#await-serverstart)
- [Service resolution and execution (`Server.main`)](#service-resolution-and-execution-servermain)
  - [Process object](#process-object)
  - [Choosing `system` vs `manifest`](#choosing-system-vs-manifest)
  - [Unknown service behavior](#unknown-service-behavior)
  - [Executing by provider type](#executing-by-provider-type)
    - [Primitive providers](#primitive-providers)
    - [Object providers (subapps)](#object-providers-subapps)
    - [Function providers](#function-providers)
- [`Server.Memory`](#servermemory)
- [Service naming: `Server.handle(service)`](#service-naming-serverhandleservice)
- [Typical manifest/system hooks](#typical-manifestsystem-hooks)
- [Summary](#summary)

This file exports (as the default export) the **app function** from an already-created and already-started **Server** instance.

At runtime the module:

1. Instantiates the `Server` class (`new class Server { ... }()`),
2. Calls `.start()`,
3. Logs any startup error to `console.error`.

The Server implements a small service runtime:

- A **manifest** object contains services (usually functions/values/objects) exposed by the app.
- A **system** object contains system-level services (setup/start hooks, shared services, etc.).
- Calling `app(service, ...args)` resolves `service` to a property on either `system` or `manifest` and executes/returns it.

---

## Exported behavior

```js
import server from './server.js';
// `server` is the resolved value of: await new Server().start()
// start() returns server.app (the callable function)
```

Because the module does `export default await ...start()`, the default export is the **app function** (not the Server instance).

---

## Core concepts

### 1) `manifest`

Created by default via `new Manifest` from `@shfaddy/engineer/manifest`.

The manifest is treated as a container for services. Service names are mapped to property names using `Server.handle(service)`:

- String service name: `"foo"` → property `"$foo"`
- Symbol service name: `Symbol.for('setup')` → property `"$_setup"` (using `Symbol.keyFor`)

So a manifest service might be defined as:

- `manifest.$hello = (process, name) => 'Hello ' + name`
- `manifest.$_main = (process, ...argv) => { ... }`

The constructor also ensures:

- `manifest.memory` exists and is a `Server.Memory` instance (restricted Map).
- if a parent app exists, `manifest.owner` is defined and points to the parent app function.

### 2) `system`

Provided by default via `new System` from `@shfaddy/engineer/system`.

The system is used for lifecycle hooks and (optionally) for service resolution.

System hooks used by `start()`:

- If `manifest.$_setup` exists, it will call `app(Symbol.for('setup'))`.
- If `system.$_start` exists and system has not been started, it will call `app(Symbol.for('start'))`.

The started flag is tracked on the system object under:

- `system[Symbol.for('started')]`

This prevents multiple start calls across nested apps that share the same system.

### 3) `app(...)`

`app` is a bound function created from `Server.main` and stored on both:

- `this.app` (the server instance), and
- `manifest.app` (as a non-enumerable property via `defineProperty`).

`app` is the single entry point:

```js
await app(service, ...args)
```

Internally it builds a `process` object and resolves the service to a provider.

---

## Class API

### `new Server(manifest?, details?)`

Signature:

```js
constructor(manifest = new Manifest, details = { system: new System })
```

- `manifest`: service container for this app.
- `details`: contextual info, used mostly for nesting/subapps:
  - `details.system`: the shared system object.
  - `details.owner`: parent Server instance when this is a subapp.
  - `details.process`: the parent process when a subapp is invoked.

Additional behaviors:

- `this.cache = new Map()` caches subapps created from object providers.

### `await server.start()`

Runs lifecycle hooks:

1. Setup hook (manifest-level):
   - If `manifest.$_setup` is defined → `app(Symbol.for('setup'))`
2. Start hook (system-level, once per system):
   - If `system.$_start` is defined and `system[Symbol.for('started')]` is not set → `app(Symbol.for('start'))`

Returns: `this.app`.

---

## Service resolution and execution (`Server.main`)

### Process object

`Server.Process` is a minimal class:

```js
static Process = class Process { argv = [] };
```

When `app(...)` is called, `main` creates a `process`:

- If the first argument is already a `Process`, it clones it via `Object.create(process)` and consumes it.
- Otherwise it creates a new `Process`.

`process` fields set by `main`:

- `process.app`: the callable `app` function.
- `process.argv`: remaining arguments.
- `process.service`: the service name (first non-process argument).
- `process.handle`: the computed property name (`$name` or `$_symbolKey`).
- `process.scope`: either `system` or `manifest` (where the provider was found).
- `process.provider`: the resolved provider (value/function/object/class).
- `process.owner`: parent app function (only when nested).
- `process.output`: return value of the provider execution.

### Choosing `system` vs `manifest`

Resolution rules:

1. Compute `handle` from `service`.
2. Prefer **system** if:
   - the service is a `symbol`, OR `manifest.priority !== true`,
   - AND `system[handle]` exists.
3. Otherwise read from `manifest[handle]`.

In other words:

- Symbols typically map to lifecycle/internal services, so they are allowed to resolve from `system`.
- If `manifest.priority === true`, manifest is preferred for non-symbol services.

### Unknown service behavior

If the resolved provider is `undefined`:

- If a service was provided, it is unshifted back into `process.argv`.
- If `process.scope.$_main` exists, it calls the app main fallback:

  ```js
  return await process.app(process, Symbol.for('main'), ...process.argv)
  ```

- If no service was provided (`service === undefined`), it returns `undefined`.
- Otherwise it throws:

  ```js
  ReferenceError("Unknown service: " + process.service.toString())
  ```

### Executing by provider type

Execution dispatch is done via:

```js
await this[typeof process.provider](process)
```

There are handlers for:

- primitives (`boolean`, `number`, `string`) → `primitive(process)`
- `object` → `object(process)`
- `function` → `function(process)`

#### Primitive providers

If a service provider is a boolean/number/string, it is returned directly:

```js
process.output = process.provider
```

#### Object providers (subapps)

If a provider is an **object**, it is treated as a **sub-manifest** for a nested app.

- A subapp Server is created and cached per provider object identity.
- The subapp shares the same `system` (via `details`) and receives:
  - `details.process` (current process)
  - `details.owner` (current server)

Then the call is forwarded into the subapp:

```js
process.output = await subapp.app(process, ...process.argv)
```

This enables hierarchical manifests where an object represents a namespace/sub-application.

#### Function providers

If the provider is a function, there are two modes:

1) **Class/constructor registration mode**

If the provider equals its prototype constructor:

```js
process.provider === process.provider?.prototype?.constructor
```

Then it is treated like a class to be instantiated and registered as a service.

Behavior:

- Requires another argument: the service name to register under.
  - If missing → throws `ReferenceError`.
- Ensures the service does not already exist on `process.scope`.
- Instantiates and registers:

  ```js
  process.scope[handle] = new Provider(process.system ?? this.system)
  ```

- Then immediately invokes the newly registered service:

  ```js
  process.output = await this.app(process, process.service, ...process.argv)
  ```

2) **Normal function service mode**

Otherwise, it calls the provider with:

- `this` bound to `process.scope` (either system or manifest)
- arguments: `(process, ...process.argv)`

```js
process.output = await process.provider.call(process.scope, process, ...process.argv)
```

---

## `Server.Memory`

`Server.Memory` extends `Map` but restricts value types.

Allowed value types:

- `boolean`
- `number`
- `string`

Any other type throws `TypeError`:

> App memory could not record a value whose type is X. Only booleans, numbers and strings can be recorded.

This is used as `manifest.memory`.

---

## Service naming: `Server.handle(service)`

```js
static handle(service) {
  return typeof service === 'symbol'
    ? '$_' + Symbol.keyFor(service)
    : '$' + service;
}
```

Examples:

- `app('ping')` looks for `$ping`.
- `app(Symbol.for('start'))` looks for `$_start`.

Note: for symbols, `Symbol.keyFor(service)` only works for global symbols (created with `Symbol.for`). If a non-global symbol is used, `Symbol.keyFor` returns `undefined`, producing a handle like `$_undefined`.

---

## Typical manifest/system hooks

Minimal lifecycle hooks:

```js
// in system
system.$_start = async (process) => { /* start runtime */ }

// in manifest
manifest.$_setup = async (process) => { /* setup app */ }
```

Fallback main handler:

```js
manifest.$_main = async (process, ...argv) => {
  // argv includes the original service if it was unknown
}
```

---

## Summary

- The exported default is a callable `app` function.
- Services live on `manifest` and/or `system`, addressed by `$name` / `$_symbolKey` handles.
- Providers can be primitives (returned), functions (invoked), objects (nested subapps), or classes (instantiated and registered).
- Startup runs `setup` (manifest) and `start` (system, once per system instance).

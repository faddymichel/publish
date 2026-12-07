## Review of `server.js`

### What it is
`server.js` exports a callable **app function** produced by an auto-instantiated `Server` class:

- The module immediately does: `new class Server { ... }().start()`
- The default export resolves to `this.app` (a bound function to `Server.main`).

So consumers import an **async service dispatcher** rather than a `Server` instance.

---

### Core runtime model
Services live on two objects:

- `manifest`: app/service container (defaults to `new Manifest`)
- `system`: shared runtime container (defaults to `new System`)

A service request is `app(service, ...args)`.

Service name → property handle mapping is via `Server.handle(service)`:

- `'foo'` → `'$foo'`
- `Symbol.for('setup')` → `'$_setup'`

`start()` triggers lifecycle:

- If `manifest.$_setup` exists: `app(Symbol.for('setup'))`
- If `system.$_start` exists and not started before: `app(Symbol.for('start'))`
  - uses `system[Symbol.for('started')]` as a once-flag shared across nested apps.

---

### `Server.main(...)`: dispatch details
Each call constructs a `process` object:

- If first arg is already a `Server.Process`, it uses `Object.create(oldProcess)` and consumes it.
  - This is effectively a lightweight “process chaining” / inheritance model.
- Otherwise it creates a new `Process`.

Then:

1. Sets `process.service` from the first remaining arg.
2. Computes `process.handle`.
3. Chooses the **scope** (where to look up the provider):
   - If `(service is symbol OR manifest.priority !== true) AND system[handle] exists` → resolve from `system`.
   - Else resolve from `manifest`.
4. If provider is `undefined`:
   - It pushes the original service back into `process.argv` (so fallback can see it).
   - If `process.scope.$_main` exists: calls `app(process, Symbol.for('main'), ...argv)`.
     - Note: fallback is looked up on the *same scope that was chosen* (system vs manifest).
   - If no service was provided: returns `undefined`.
   - Else throws `ReferenceError("Unknown service: ...")`.
5. If provider exists: it dispatches by provider type:

```js
await this[typeof provider](process)
```

Handlers are implemented for:

- `boolean` / `number` / `string` → returned as-is
- `object` → treated as a sub-manifest (nested app)
- `function` → invoked (or instantiated/registered if treated as a class)

---

### Subapps (object providers)
If a provider is an object, it is interpreted as a **nested manifest**:

- A sub-`Server` is created with that object as its `manifest`.
- It inherits `details` (via `Object.create(this.details)`) and adds:
  - `process` (the current process)
  - `owner: this` (so `manifest.owner` becomes parent’s `app`)
- Subapps are cached by provider identity in `this.cache`.
- The original call is forwarded into the subapp:

```js
process.output = await subapp.app(process, ...process.argv)
```

This is a clean mechanism for namespacing: `{ $users: { $list(){...} } }` etc.

---

### Function providers: two modes
1) **“Class registration” mode**

The check:

```js
process.provider === process.provider?.prototype?.constructor
```

is a common way to detect a constructor/class function.

In this mode:

- It expects another argument: the service name under which to register an instance.
- It forbids overwriting an existing service on the chosen scope.
- It instantiates with `(process.system ?? this.system)`.
  - However, `process.system` is never assigned in `main()`, so in practice it always falls back to `this.system` unless some external code injected `process.system` earlier.
- It then immediately calls the newly registered service.

2) **Normal service function mode**

Invoked with:

- `this` = `process.scope` (manifest/system)
- args = `(process, ...process.argv)`

---

### Memory model
The constructor ensures `manifest.memory` exists and is a `Server.Memory`.

`Server.Memory` extends `Map` but restricts values to primitives:

- boolean / number / string allowed
- everything else throws

This can be useful for env-like flags or persistent small state without complex object graphs.

---

### Notable strengths
- Compact, flexible service runtime with:
  - lifecycle hooks
  - scope resolution (system vs manifest)
  - nested apps via object providers
  - fallback main handler
  - process object that can be threaded through calls
- The caching of subapps avoids re-running setup/start for the same sub-manifest.
- Using `Symbol.for(...)` with `Symbol.keyFor` gives predictable handles for internal hooks.

---

### Potential issues / edge cases
1) **`Server.handle(service)` throws on `undefined`**

`main()` always does:

```js
process.handle = handle(process.service = argv.shift())
```

If the caller does `app()` with no args, `service` becomes `undefined`, `typeof service` is `'undefined'`, and `handle()` will throw `TypeError`.

Yet later code suggests `service === undefined` is meant to be a valid “no-op / return undefined” case.

So either:
- `main()` should special-case missing service *before* calling `handle`, or
- `handle()` should accept `undefined` and return something like `undefined`.

2) **Fallback `$_main` lookup depends on chosen scope**

When provider is missing, it checks `process.scope.$_main` — but `process.scope` is whichever object was chosen for lookup.

That means:
- If `system` was preferred (e.g., `manifest.priority !== true`) but the fallback main exists on the manifest, it will not run.

If the design intent is “manifest main fallback”, then the fallback should be checked on manifest explicitly (or checked on both).

3) **`await (scope)[handle]` doesn’t await promises**

`await scope[handle]` only awaits the property value if it is a Promise *already stored there*.

That’s fine, but it does **not** handle the common case where provider is a getter that returns a Promise unless the getter returns one (which it would). So this is mostly okay; just note that `await` here is not doing anything for normal values.

4) **Constructor detection may misclassify some functions**

`fn === fn.prototype?.constructor` is usually true for normal functions too (not only classes). For example:

```js
function f() {}
f === f.prototype.constructor // true
```

So *any* normal function with a prototype (most functions) will be treated as a class/constructor here.

That means the runtime will often try to “register” the function instead of calling it as a service.

If the intent is to only treat `class` declarations/constructors specially, you may need a stricter test (e.g., `(/^class\s/.test(Function.prototype.toString.call(fn)))`) or a marker property.

5) **`process.system` is referenced but not set**

In class registration mode:

```js
new process.provider(process.system !== undefined ? process.system : this.system)
```

But `process.system` is never populated in `main()`. If you expect per-process system overrides, you should set it.

---

### Overall
The file implements a minimalist but powerful service container with nested-app support and lifecycle hooks. The biggest practical concern is the function/class detection logic: as written, many ordinary service functions will be treated as constructors, which will break normal invocation unless your manifests only use arrow functions (which don’t have a prototype) or you intentionally rely on constructor registration behavior.

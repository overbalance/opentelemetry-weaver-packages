# TypeScript Code Generation

Generates TypeScript constants for the attributes, metrics and events a
semantic convention registry defines.

Stability: Development
Owners: @open-telemetry/weaver-package-maintainers

> **Requires weaver 0.28.0 or later.** Older versions are untested.

## Usage

Point weaver at this package - no need to copy it into your repo. Pin a tag or
commit instead of `main` if you want reproducible output.

```bash
weaver registry generate -r ./model --v2 \
  -t 'https://github.com/open-telemetry/opentelemetry-weaver-packages.git@main[templates/codegen]' \
  typescript ./src/semconv
```

This writes up to three files, skipping any that would be empty.

`attributes.ts` has, for each attribute:

- A key constant, e.g. `export const ATTR_HTTP_REQUEST_METHOD = 'http.request.method' as const;`.
- For a template attribute, a function that builds the key, e.g.
  ``export const ATTR_HTTP_REQUEST_HEADER = (key: string) => `http.request.header.${key}`;``.
- For an enum attribute, one constant per member, e.g.
  `export const HTTP_REQUEST_METHOD_VALUE_GET = "GET" as const;`.

`metrics.ts` has a name constant for each metric, e.g.
`export const METRIC_HTTP_SERVER_REQUEST_DURATION = 'http.server.request.duration' as const;`,
and `events.ts` one for each event, e.g.
`export const EVENT_APP_CRASH = 'app.crash' as const;`.

Each constant carries a JSDoc block built from the definition: the brief,
`@example` for each example, `@note`, `@experimental` for anything not stable,
and `@deprecated` with the deprecation note.

Only definitions this registry owns are generated. Attributes from a
dependency stay in that dependency's own generated code, even when this
registry imports a group that uses them. Metrics and events this registry
pulls in with `imports` are skipped too, unless `include_imported` is set.

## Configuration

Set params on the command line with `--param key=value`, or in a YAML file
passed with `--params`. Values are parsed as YAML, so
`--param 'include_keys=["myapp.session.id"]'` works. The tables below list the
defaults.

### Output toggles

| Param | Default | Effect |
| --- | --- | --- |
| `generate_attributes` | `true` | Generate `attributes.ts`. |
| `generate_metrics` | `true` | Generate `metrics.ts`. |
| `generate_events` | `true` | Generate `events.ts`. |

### Selection

| Param | Default | Effect |
| --- | --- | --- |
| `stable_only` | `false` | Keep only stable attributes, enum members, metrics and events. |
| `exclude_deprecated` | `false` | Drop deprecated definitions. By default they are generated with `@deprecated`, so code that uses them keeps compiling. |
| `exclude_root_namespace` | `[]` | Namespaces to drop, e.g. `["foo", "bar"]`. |
| `include_keys` | `[]` | Attribute keys to generate. Empty generates every attribute. Metrics and events are not affected. |
| `exclude_keys` | `[]` | Attribute keys to skip. |
| `include_imported` | `false` | Also generate the metrics and events this registry imports from a dependency. |

### Naming

| Param | Default | Effect |
| --- | --- | --- |
| `attribute_prefix` | `ATTR_` | Prefix of each attribute key constant. Enum member constants are always `<KEY>_VALUE_<MEMBER>`. |
| `metric_prefix` | `METRIC_` | Prefix of each metric name constant. |
| `event_prefix` | `EVENT_` | Prefix of each event name constant. |

### Doc comments

| Param | Default | Effect |
| --- | --- | --- |
| `header_lines` | `[]` | Lines of a block comment written at the top of the file, e.g. a license. Quote lines that contain `: `, or YAML reads them as maps. |
| `package_name` | `""` | Package named in the `@experimental` text: "...breaking changes in minor releases of `<package_name>`." |
| `emphasize_rfc2119` | `false` | Bold RFC 2119 keywords (`MUST`, `SHOULD`, ...) in doc comments. |

For example, a params file for a package published as `@example/semconv`:

```yaml
params:
  header_lines:
    - "Copyright Example Authors"
    - "SPDX-License-Identifier: Apache-2.0"
  package_name: "@example/semconv"
  stable_only: true
```

## Tests

Each directory under [`tests`](tests) is a registry and the output expected
from it: [`attributes`](tests/attributes) and [`signals`](tests/signals)
cover the default output, [`params`](tests/params) the toggle, selection,
naming and doc comment params, [`include-keys`](tests/include-keys)
generating a few keys only, [`imports`](tests/imports) that imported
definitions are not generated, and [`imports-included`](tests/imports-included)
`include_imported`.

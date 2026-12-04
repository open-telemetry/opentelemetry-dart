# opentelemetry_semantics

OpenTelemetry semantic conventions for Dart: typed attribute keys and values,
generated from the [core semantic conventions registry](https://github.com/open-telemetry/semantic-conventions)
and the [client-side semantic conventions registry](https://github.com/open-telemetry/semantic-conventions-client-side).

Not released yet. See the [repository README](../../README.md) and the
[package design](../../docs/design/packages.md).

## Usage

```dart
import 'package:opentelemetry_semantics/opentelemetry_semantics.dart';

span.setStringAttribute(DbAttributes.dbSystemName, DbSystemNameValues.postgresql);
span.setStringAttribute(DbAttributes.dbCollectionName, 'orders');
span.setIntAttribute(HttpAttributes.httpResponseStatusCode, 200);
```

- **Keys** are grouped by root namespace (`DbAttributes`, `HttpAttributes`,
  ...). A key is an extension type over `String`, so it can be passed
  anywhere an attribute name is expected. Its type argument is the type of
  value it takes: `DbAttributes.dbSystemName` is an
  `AttributeKey<DbSystemName>`.
- **Values** of attributes with a list of defined values are in a `...Values`
  class: `DbSystemNameValues.postgresql`. A value is an extension type over
  `String` or `int` (`DbSystemName`), so it can be passed anywhere a `String`
  or `int` is expected. Other values are allowed, as plain strings or ints, or
  wrapped to show the intent: `DbSystemName('surrealdb')`.
- **Template keys**, whose name ends with a part you choose, are functions:
  `HttpAttributes.httpRequestHeader('Content-Type')` is
  `http.request.header.content-type`. Keys that the conventions require in
  lowercase are lowercased.
- **Custom keys** for attributes outside the conventions:
  `const cartId = AttributeKey<String>('myapp.cart.id');`

Attributes owned by the client-side registry (browser and mobile apps) are
in a separate library:

```dart
import 'package:opentelemetry_semantics/client.dart';
```

Client type names have `Client` after the root namespace, such as
`BrowserClientAttributes` (next to the core `BrowserAttributes`) and
`BrowserClientNavigationType`.

Deprecated keys and values are generated with `@Deprecated` and the
replacement from the registry, except those the registry excludes from code
generation. Value names that are Dart reserved words get a `$` suffix
(`FeatureFlagEvaluationReasonValues.default$`).

## Regenerating the code

The code in `lib/src/core/` and `lib/src/client/` is generated. See
[tool/semconv/README.md](tool/semconv/README.md).

# opentelemetry_semantics

OpenTelemetry semantic conventions for Dart: typed attribute keys and values,
generated from the [core semantic conventions registry](https://github.com/open-telemetry/semantic-conventions)
and the [client-side semantic conventions registry](https://github.com/open-telemetry/semantic-conventions-client-side).

Not released yet. See the [repository README](../../README.md) and the
[package design](../../docs/design/packages.md).

## Usage

```dart
import 'package:opentelemetry_semantics/opentelemetry_semantics.dart';

span.setStringAttribute(Db.dbSystemName, DbSystemNameValues.postgresql);
span.setStringAttribute(Db.dbCollectionName, 'orders');
span.setIntAttribute(Http.httpResponseStatusCode, 200);
```

- **Keys** are grouped by root namespace (`Db`, `Http`, ...). A namespace
  whose name would clash with a common Dart or Flutter type gets an
  `Attributes` suffix: `ErrorAttributes`, `ExceptionAttributes`,
  `FileAttributes`, `ProcessAttributes`, `EventAttributes`,
  `ClientAttributes`, `ContainerAttributes`, `StateAttributes`. A key is an extension type over
  `String`, so it can be passed anywhere an attribute name is expected. Its
  type argument is the type of value it takes: `Db.dbSystemName` is an
  `AttributeKey<DbSystemName>`.
- **Name clashes** with other packages (`Service` in `package:grpc`) are solved
  with an import prefix:
  `import 'package:opentelemetry_semantics/opentelemetry_semantics.dart' as semconv;`
- **Values** of attributes with a list of defined values are in a `...Values`
  class: `DbSystemNameValues.postgresql`. A value is an extension type over
  `String` or `int` (`DbSystemName`), so it can be passed anywhere a `String`
  or `int` is expected. Other values are allowed unless the attribute's
  documentation says otherwise, as plain strings or ints, or wrapped to show
  the intent: `DbSystemName('surrealdb')`.
- **Template keys**, whose name ends with a part you choose, are functions:
  `Http.httpRequestHeader('Content-Type')` is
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
`BrowserClient` and `BrowserClientNavigationType`. Some namespaces exist in
both registries, so this avoids name clashes when you import both libraries.

Deprecated keys and values are generated with `@Deprecated` and the
replacement from the registry, except those the registry excludes from code
generation. Value names that are Dart reserved words get a `$` suffix
(`FeatureFlagEvaluationReasonValues.default$`).

## Regenerating the code

The code in `lib/src/core/` and `lib/src/client/` is generated. See
[tool/semconv/README.md](tool/semconv/README.md).

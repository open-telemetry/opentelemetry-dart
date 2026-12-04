// Copyright The OpenTelemetry Authors
// SPDX-License-Identifier: Apache-2.0

// The tests use deprecated members on purpose. Dart 3.8 reports that.
// ignore_for_file: deprecated_member_use_from_same_package

import 'package:opentelemetry_semantics/client.dart' as client;
import 'package:opentelemetry_semantics/opentelemetry_semantics.dart';
import 'package:test/test.dart';

void main() {
  group('keys', () {
    test('are their attribute names', () {
      expect(DbAttributes.dbSystemName, 'db.system.name');
      expect(HttpAttributes.httpRequestMethod.name, 'http.request.method');
      expect(ServiceAttributes.serviceName, 'service.name');
    });

    test('are typed by their value type', () {
      // Extension types are erased at runtime, so `isA` cannot check this.
      // These assignments only compile with the right static key types.
      const AttributeKey<DbSystemName> system = DbAttributes.dbSystemName;
      const AttributeKey<String> service = ServiceAttributes.serviceName;
      const AttributeKey<int> status = HttpAttributes.httpResponseStatusCode;
      final AttributeKey<List<String>> header =
          HttpAttributes.httpRequestHeader('accept');
      const DbSystemName value = DbSystemNameValues.postgresql;
      expect(
        [system, service, status, header, value],
        [
          'db.system.name',
          'service.name',
          'http.response.status_code',
          'http.request.header.accept',
          'postgresql',
        ],
      );
    });

    test('can be used as map keys next to plain strings', () {
      final attributes = <String, Object>{
        DbAttributes.dbSystemName: DbSystemNameValues.postgresql,
      };
      expect(attributes['db.system.name'], 'postgresql');
    });
  });

  group('template keys', () {
    test('complete the attribute name', () {
      // Kubernetes label keys are case-sensitive: kept as they are.
      expect(K8sAttributes.k8sPodLabel('App.Tier'), 'k8s.pod.label.App.Tier');
    });

    test('lowercase the key when the conventions require it', () {
      expect(
        HttpAttributes.httpRequestHeader('Content-Type'),
        'http.request.header.content-type',
      );
      expect(
        RpcAttributes.rpcResponseTrailer('X-Trace'),
        'rpc.response.trailer.x-trace',
      );
      // Deprecated; required lowercase in the conventions it comes from.
      expect(
        RpcAttributes.rpcGrpcRequestMetadata('My-Key'),
        'rpc.grpc.request.metadata.my-key',
      );
    });
  });

  group('string values', () {
    test('are their wire values', () {
      expect(DbSystemNameValues.postgresql, 'postgresql');
      expect(HttpRequestMethodValues.get, 'GET');
      expect(DbSystemNameValues.postgresql, isA<String>());
    });

    test('list the non-deprecated values', () {
      expect(
        HttpRequestMethodValues.values,
        contains(HttpRequestMethodValues.get),
      );
      expect(OsTypeValues.values, contains(OsTypeValues.zos));
      expect(OsTypeValues.values, isNot(contains(OsTypeValues.zOs)));
    });

    test('allow custom values', () {
      const custom = DbSystemName('surrealdb');
      expect(custom, 'surrealdb');
      expect(DbSystemNameValues.values, isNot(contains(custom)));
    });

    test('escape names that are not valid members', () {
      expect(FeatureFlagEvaluationReasonValues.default$, 'default');
      expect(JvmThreadStateValues.new$, 'new');
    });
  });

  group('int values', () {
    test('are ints', () {
      expect(RpcGrpcStatusCodeValues.ok, 0);
      expect(RpcGrpcStatusCodeValues.ok, isA<int>());
      expect(CpythonGcGenerationValues.generation2, 2);
      expect(CpythonGcGenerationValues.values, [0, 1, 2]);
    });
  });

  group('deprecated members', () {
    test('are still generated', () {
      expect(HttpAttributes.httpMethod, 'http.method');
      expect(OsTypeValues.zOs, 'z_os');
    });

    test('excluded from code generation are left out', () {
      // The registry excludes `azure_vm` and `process.context_switch_type`,
      // whose Dart names equal their replacements'. Only these remain.
      expect(CloudPlatformValues.azureVm, 'azure.vm');
      expect(CloudPlatformValues.values, isNot(contains('azure_vm')));
      expect(
        ProcessAttributes.processContextSwitchType,
        'process.context_switch.type',
      );
    });

    test('get a Deprecated suffix when they clash with Flutter types', () {
      // `State` would clash with Flutter's `State` in every widget file.
      expect(StateAttributes.state, 'state');
      const AttributeKey<StateDeprecated> key = StateAttributes.state;
      expect(key, 'state');
      expect(StateDeprecatedValues.idle, 'idle');
    });
  });

  group('client library', () {
    test('has the client-owned attributes', () {
      expect(
        client.BrowserClientAttributes.browserNavigationType,
        'browser.navigation.type',
      );
      expect(client.BrowserClientNavigationTypeValues.push, 'push');
      // Compiles only with the right static key type (see 'keys' above).
      const AttributeKey<client.BrowserClientNavigationType> key =
          client.BrowserClientAttributes.browserNavigationType;
      expect(key, 'browser.navigation.type');
    });

    test('put Client after the root namespace in type names', () {
      expect(client.EnduserClientAttributes.enduserId, 'enduser.id');
      expect(BrowserAttributes.browserLanguage, 'browser.language');
    });
  });
}

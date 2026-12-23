// Copyright The OpenTelemetry Authors
// SPDX-License-Identifier: Apache-2.0

// The tests use deprecated members on purpose. Dart 3.8 reports that.
// ignore_for_file: deprecated_member_use_from_same_package

import 'dart:io';

import 'package:opentelemetry_semantics/client.dart' as client;
import 'package:opentelemetry_semantics/opentelemetry_semantics.dart';
import 'package:test/test.dart';

void main() {
  group('keys', () {
    test('are their attribute names', () {
      expect(Db.dbSystemName, 'db.system.name');
      expect(Http.httpRequestMethod.name, 'http.request.method');
      expect(Service.serviceName, 'service.name');
    });

    test('are typed by their value type', () {
      // Extension types are erased at runtime, so `isA` cannot check this.
      // These assignments only compile with the right static key types.
      const AttributeKey<DbSystemName> system = Db.dbSystemName;
      const AttributeKey<String> service = Service.serviceName;
      const AttributeKey<int> status = Http.httpResponseStatusCode;
      final AttributeKey<List<String>> header = Http.httpRequestHeader(
        'accept',
      );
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

    test('keep an Attributes suffix on namespaces that clash with common '
        'types', () {
      // `Error` and `Exception` are dart:core types, `File` a dart:io one,
      // `Client` one in package:web and package:http.
      expect(ClientAttributes.clientAddress, 'client.address');
      expect(ErrorAttributes.errorType, 'error.type');
      expect(ExceptionAttributes.exceptionMessage, 'exception.message');
      expect(FileAttributes.filePath, 'file.path');
    });

    test('can be used as map keys next to plain strings', () {
      final attributes = <String, Object>{
        Db.dbSystemName: DbSystemNameValues.postgresql,
      };
      expect(attributes['db.system.name'], 'postgresql');
    });
  });

  group('template keys', () {
    test('complete the attribute name', () {
      // Kubernetes label keys are case-sensitive: kept as they are.
      expect(K8s.k8sPodLabel('App.Tier'), 'k8s.pod.label.App.Tier');
    });

    test('lowercase the key when the conventions require it', () {
      expect(
        Http.httpRequestHeader('Content-Type'),
        'http.request.header.content-type',
      );
      expect(Rpc.rpcResponseTrailer('X-Trace'), 'rpc.response.trailer.x-trace');
      // Deprecated; required lowercase in the conventions it comes from.
      expect(
        Rpc.rpcGrpcRequestMetadata('My-Key'),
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
      expect(Http.httpMethod, 'http.method');
      expect(OsTypeValues.zOs, 'z_os');
    });

    test('excluded from code generation are left out', () {
      // The registry excludes `azure_vm` and `process.context_switch_type`,
      // whose Dart names equal their replacements'. Only these remain.
      expect(CloudPlatformValues.azureVm, 'azure.vm');
      expect(
        ProcessAttributes.processContextSwitchType,
        'process.context_switch.type',
      );
      // `values` never lists deprecated values, so look in the source.
      expect(
        File('lib/src/core/cloud_attributes.dart').readAsStringSync(),
        isNot(contains("'azure_vm'")),
      );
      expect(
        File('lib/src/core/process_attributes.dart').readAsStringSync(),
        isNot(contains("'process.context_switch_type'")),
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
        client.BrowserClient.browserNavigationType,
        'browser.navigation.type',
      );
      expect(client.BrowserClientNavigationTypeValues.push, 'push');
      // Compiles only with the right static key type (see 'keys' above).
      const AttributeKey<client.BrowserClientNavigationType> key =
          client.BrowserClient.browserNavigationType;
      expect(key, 'browser.navigation.type');
    });

    test('put Client after the root namespace in type names', () {
      expect(client.EnduserClient.enduserId, 'enduser.id');
      expect(Browser.browserLanguage, 'browser.language');
    });
  });
}

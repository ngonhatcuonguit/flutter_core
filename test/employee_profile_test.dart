import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_core_project/data/data_sources/remote/employee_profile_api_service.dart';
import 'package:flutter_core_project/presentation/pages/profile/user_info_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _profilePath = '/api/employee/profile';
const _dependentsPath = '$_profilePath/dependents';

final _profile = {
  'status': 'success',
  'data': {
    'personal': {
      'employeeId': 'TEST-01',
      'fullName': 'Casey Example',
      'department': 'Operations',
      'position': 'Operator',
      'birthDate': '1990-06-02',
      'nationalId': 'TEST-ID-428',
      'bankAccount': 'TEST-ACCOUNT',
    },
    'recognition': {
      'thankYou': 12,
      'bear': 4,
      'stepUp': 2,
      'total': 18,
      'from': '2026-12-01',
      'to': '2026-12-12',
      'trend': [
        {'month': 12, 'count': 3},
      ],
      'notes': [
        {
          'sender': 'Test colleague',
          'description': 'Thank you for helping.',
          'date': '2026-12-10',
        },
      ],
    },
  },
};

final _dependents = {
  'status': 'success',
  'data': [
    {
      'fullName': 'Alex Example',
      'relationship': 'Child',
      'taxCode': 'TEST-DEP-TAX',
    },
  ],
};

class _ProfileAdapter implements HttpClientAdapter {
  final requests = <RequestOptions>[];
  Object profile = _profile;
  Object dependents = _dependents;
  int profileStatus = 200;

  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<Uint8List>? stream,
      Future<void>? cancel) async {
    requests.add(options);
    final isProfile = options.path == _profilePath;
    return ResponseBody.fromString(
      jsonEncode(isProfile ? profile : dependents),
      isProfile ? profileStatus : 200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

EmployeeProfileApiService _service(_ProfileAdapter adapter) {
  final dio = Dio(BaseOptions(baseUrl: 'https://example.invalid'));
  dio.httpClientAdapter = adapter;
  return EmployeeProfileApiService(dio);
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('reads both profile endpoints for the signed-in user', () async {
    final adapter = _ProfileAdapter();
    final service = _service(adapter);

    final profile = await service.getProfile();
    expect(profile.personal['fullName'], 'Casey Example');
    expect(profile.recognition!.total, 18);
    expect(profile.recognition!.trend[12], 3);
    expect((await service.getDependents()).single['relationship'], 'Child');
    expect(
        adapter.requests.map((r) => r.path), [_profilePath, _dependentsPath]);
    expect(adapter.requests.every((r) => r.method == 'GET'), isTrue);
    expect(adapter.requests.every((r) => r.queryParameters.isEmpty), isTrue);
  });

  test('distinguishes business error, malformed payload and a valid empty list',
      () async {
    final adapter = _ProfileAdapter()
      ..profile = {'status': 'error', 'data': null}
      ..dependents = {'status': 'success', 'data': {}};
    final service = _service(adapter);
    await expectLater(service.getProfile(), throwsA(isA<DioException>()));
    await expectLater(service.getDependents(), throwsFormatException);
    adapter.dependents = {'status': 'success', 'data': []};
    expect(await service.getDependents(), isEmpty);
  });

  testWidgets(
      'shows real profile, masks fields, lazily opens dependents and recognition',
      (tester) async {
    final adapter = _ProfileAdapter();
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester
        .pumpWidget(MaterialApp(home: UserInfoPage(api: _service(adapter))));
    await tester.pumpAndSettle();

    expect(find.text('Casey Example'), findsWidgets);
    expect(find.text('TEST-ID-428'), findsNothing);
    expect(adapter.requests.map((r) => r.path), [_profilePath]);

    await tester.ensureVisible(find.byTooltip('Show National ID'));
    await tester.tap(find.byTooltip('Show National ID'));
    await tester.pump();
    expect(find.text('TEST-ID-428'), findsOneWidget);

    await tester.tap(find.text('Dependents'));
    await tester.pumpAndSettle();
    expect(find.text('Alex Example'), findsOneWidget);
    expect(find.text('TEST-DEP-TAX'), findsNothing);
    expect(
        adapter.requests.map((r) => r.path), [_profilePath, _dependentsPath]);

    await tester.tap(find.text('Recognition'));
    await tester.pumpAndSettle();
    expect(find.text('Recognition points'), findsOneWidget);
    expect(find.text('18'), findsOneWidget);
  });

  testWidgets('reports a gateway error and retries the profile request',
      (tester) async {
    final adapter = _ProfileAdapter()..profileStatus = 502;
    await tester
        .pumpWidget(MaterialApp(home: UserInfoPage(api: _service(adapter))));
    await tester.pumpAndSettle();
    expect(find.text('Unable to load the information.'), findsOneWidget);

    adapter.profileStatus = 200;
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text('Casey Example'), findsWidgets);
    expect(adapter.requests.map((r) => r.path), [_profilePath, _profilePath]);
  });

  testWidgets('separates empty dependents from errors in dark mode',
      (tester) async {
    final adapter = _ProfileAdapter()
      ..dependents = {'status': 'success', 'data': []};
    await tester.binding.setSurfaceSize(const Size(320, 568));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData.dark(),
      home: UserInfoPage(api: _service(adapter)),
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dependents'));
    await tester.pumpAndSettle();
    expect(find.text('No dependents on file.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

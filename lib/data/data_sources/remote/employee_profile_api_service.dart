import 'package:dio/dio.dart';
import 'package:flutter_core_project/data/models/employee_profile/employee_profile.dart';

class EmployeeProfileApiService {
  EmployeeProfileApiService(this._dio);

  final Dio _dio;
  static const _path = '/api/employee/profile';

  Future<EmployeeProfile> getProfile() async {
    final data = await _get(_path);
    if (data is! Map) throw const FormatException('Invalid employee profile');
    return EmployeeProfile.fromJson(Map<String, dynamic>.from(data));
  }

  Future<List<Map<String, String>>> getDependents() async {
    final data = await _get('$_path/dependents');
    if (data is! List || data.any((row) => row is! Map)) {
      throw const FormatException('Invalid employee dependents');
    }
    return data.cast<Map>().map((row) {
      return employeeStringFields(Map<String, dynamic>.from(row));
    }).toList();
  }

  Future<Object?> _get(String path) async {
    final response = await _dio.get<dynamic>(
      path,
      options: Options(
        extra: const {
          'skipErrorDialog': true,
          'handleUnauthorized': true,
        },
        validateStatus: (status) => status != null && status < 500,
      ),
    );
    final body = response.data;
    if (response.statusCode != 200 ||
        body is! Map ||
        body['status'] != 'success') {
      throw DioException(
        requestOptions: response.requestOptions,
        response: response,
        type: DioExceptionType.badResponse,
        message: 'Could not load employee profile',
      );
    }
    return body['data'];
  }
}

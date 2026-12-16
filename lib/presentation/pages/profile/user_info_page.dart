import 'dart:math' as math;

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_core_project/data/data_sources/remote/employee_profile_api_service.dart';
import 'package:flutter_core_project/data/models/employee_profile/employee_profile.dart';
import 'package:flutter_core_project/injection_container.dart';
import 'package:flutter_core_project/services/auth_service.dart';
import 'package:intl/intl.dart';

const _green = Color(0xFF18784B);
const _mint = Color(0xFFE6F5EB);

class UserInfoPage extends StatefulWidget {
  const UserInfoPage({super.key, this.api});

  final EmployeeProfileApiService? api;

  @override
  State<UserInfoPage> createState() => _UserInfoPageState();
}

class _UserInfoPageState extends State<UserInfoPage>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs;
  late final EmployeeProfileApiService _api;
  Map<String, String> _session = const {};
  EmployeeProfile? _profile;
  List<Map<String, String>>? _dependents;
  bool _loadingProfile = false;
  bool _loadingDependents = false;
  bool _requestedDependents = false;
  Object? _profileError;
  Object? _dependentError;

  @override
  void initState() {
    super.initState();
    _api = widget.api ?? sl<EmployeeProfileApiService>();
    _tabs = TabController(length: 3, vsync: this)..addListener(_onTab);
    _loadSession();
    _loadProfile();
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  void _onTab() {
    if (_tabs.index == 1 && !_requestedDependents) _loadDependents();
  }

  Future<void> _loadSession() async {
    final values = await Future.wait([
      AuthService.getEmployeeId(),
      AuthService.getDisplayName(),
      AuthService.getPosition(),
      AuthService.getDepartment(),
      AuthService.getUserEmail(),
    ]);
    if (!mounted) return;
    const keys = [
      'employeeId',
      'fullName',
      'position',
      'department',
      'workEmail'
    ];
    setState(() {
      _session = {
        for (var index = 0; index < keys.length; index++)
          if (values[index]?.trim().isNotEmpty == true)
            keys[index]: values[index]!,
      };
    });
  }

  Future<void> _loadProfile() async {
    if (_loadingProfile) return;
    setState(() {
      _loadingProfile = true;
      _profileError = null;
    });
    try {
      final result = await _api.getProfile();
      if (mounted) setState(() => _profile = result);
    } catch (error) {
      if (mounted) {
        setState(() {
          _profileError = error;
          if (_isUnauthorized(error)) _profile = null;
        });
      }
    } finally {
      if (mounted) setState(() => _loadingProfile = false);
    }
  }

  Future<void> _loadDependents() async {
    if (_loadingDependents) return;
    setState(() {
      _requestedDependents = true;
      _loadingDependents = true;
      _dependentError = null;
    });
    try {
      final result = await _api.getDependents();
      if (mounted) setState(() => _dependents = result);
    } catch (error) {
      if (mounted) {
        setState(() {
          _dependentError = error;
          if (_isUnauthorized(error)) _dependents = null;
        });
      }
    } finally {
      if (mounted) setState(() => _loadingDependents = false);
    }
  }

  bool _isUnauthorized(Object error) =>
      error is DioException && error.response?.statusCode == 401;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final vi = Localizations.localeOf(context).languageCode == 'vi';
    final personal = {..._session, ...?_profile?.personal};

    return Scaffold(
      backgroundColor: colors.surface,
      appBar: AppBar(
        title: Text(vi ? 'Hồ sơ nhân viên' : 'Employee profile'),
        centerTitle: false,
        elevation: 0,
        backgroundColor: colors.surface,
        foregroundColor: colors.onSurface,
      ),
      body: NestedScrollView(
        headerSliverBuilder: (context, _) => [
          SliverToBoxAdapter(child: _ProfileHeader(personal: personal, vi: vi)),
        ],
        body: Column(
          children: [
            TabBar(
              controller: _tabs,
              labelColor: colors.brightness == Brightness.dark
                  ? const Color(0xFF8AD8A4)
                  : _green,
              unselectedLabelColor: colors.onSurfaceVariant,
              indicatorColor: _green,
              tabs: [
                Tab(text: vi ? 'Cá nhân' : 'Personal'),
                Tab(text: vi ? 'Thân nhân' : 'Dependents'),
                Tab(text: vi ? 'Ghi nhận' : 'Recognition'),
              ],
            ),
            Expanded(
              child: TabBarView(
                controller: _tabs,
                children: [
                  _panel(
                    'personal',
                    _loadProfile,
                    _loadingProfile,
                    _profileError,
                    vi,
                    _profile == null ? const [] : _personalCards(personal, vi),
                  ),
                  _panel(
                    'dependents',
                    _loadDependents,
                    _loadingDependents,
                    _dependentError,
                    vi,
                    _dependentCards(vi),
                  ),
                  _panel(
                    'recognition',
                    _loadProfile,
                    _loadingProfile,
                    _profileError,
                    vi,
                    _profile == null ? const [] : _recognitionCards(vi),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _panel(String key, Future<void> Function() refresh, bool loading,
      Object? error, bool vi, List<Widget> cards) {
    return RefreshIndicator(
      onRefresh: refresh,
      child: ListView(
        key: PageStorageKey(key),
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: [
          if (loading) const LinearProgressIndicator(),
          if (error != null)
            _PanelNotice(
              icon: Icons.cloud_off_outlined,
              message: _isUnauthorized(error)
                  ? (vi
                      ? 'Đăng nhập lại để xem hồ sơ.'
                      : 'Sign in again to view your profile.')
                  : (vi
                      ? 'Chưa tải được dữ liệu.'
                      : 'Unable to load the information.'),
              action: refresh,
              actionLabel: vi ? 'Thử lại' : 'Try again',
            ),
          ...cards,
        ],
      ),
    );
  }

  List<Widget> _personalCards(Map<String, String> data, bool vi) => [
        _ProfileCard(
          icon: Icons.badge_outlined,
          title: vi ? 'Thông tin cá nhân' : 'Personal details',
          data: data,
          hideWhenEmpty: true,
          fields: const [
            _Field('birthDate', 'Ngày sinh', 'Date of birth', date: true),
            _Field('nationalId', 'CMND / CCCD', 'National ID', private: true),
            _Field('nationalIdIssueDate', 'Ngày cấp', 'ID issue date',
                date: true),
            _Field('maritalStatus', 'Hôn nhân', 'Marital status'),
            _Field('ethnicity', 'Dân tộc', 'Ethnicity'),
            _Field('nationality', 'Quốc tịch', 'Nationality'),
            _Field('religion', 'Tôn giáo', 'Religion'),
            _Field('passport', 'Hộ chiếu', 'Passport', private: true),
          ],
          vi: vi,
        ),
        _ProfileCard(
          icon: Icons.contact_mail_outlined,
          title: vi ? 'Liên hệ' : 'Contact',
          data: data,
          hideWhenEmpty: true,
          fields: const [
            _Field('phone', 'Điện thoại', 'Phone', private: true),
            _Field('personalEmail', 'Email cá nhân', 'Personal email',
                private: true),
            _Field('workEmail', 'Email công ty', 'Work email'),
            _Field('currentAddress', 'Địa chỉ tạm trú', 'Current address',
                private: true),
            _Field(
                'permanentAddress', 'Địa chỉ thường trú', 'Permanent address',
                private: true),
            _Field('hometown', 'Nguyên quán', 'Hometown'),
          ],
          vi: vi,
        ),
        _ProfileCard(
          icon: Icons.work_outline_rounded,
          title: vi ? 'Công việc và thanh toán' : 'Work and payment',
          data: data,
          hideWhenEmpty: true,
          fields: const [
            _Field('hireDate', 'Ngày vào làm', 'Hire date', date: true),
            _Field('department', 'Phòng ban', 'Department'),
            _Field('position', 'Chức vụ', 'Position'),
            _Field('education', 'Trình độ', 'Education'),
            _Field('bankName', 'Ngân hàng', 'Bank'),
            _Field('bankAccount', 'Số tài khoản', 'Bank account',
                private: true),
            _Field('taxCode', 'Mã số thuế', 'Tax code', private: true),
          ],
          vi: vi,
        ),
      ];

  List<Widget> _dependentCards(bool vi) {
    final dependents = _dependents;
    if (dependents == null) return const [];
    if (dependents.isEmpty) {
      return [
        _PanelNotice(
          icon: Icons.groups_outlined,
          message:
              vi ? 'Chưa có thông tin thân nhân.' : 'No dependents on file.',
        ),
      ];
    }
    return [
      for (final dependent in dependents)
        _ProfileCard(
          icon: Icons.person_outline_rounded,
          title: dependent['fullName'] ?? (vi ? 'Thân nhân' : 'Dependent'),
          subtitle: dependent['relationship'],
          data: dependent,
          fields: const [
            _Field('birthDate', 'Ngày sinh', 'Date of birth', date: true),
            _Field('gender', 'Giới tính', 'Gender'),
            _Field('taxCode', 'Mã số thuế', 'Tax code', private: true),
            _Field('taxIssueDate', 'Ngày cấp mã số thuế', 'Tax code issue date',
                date: true),
            _Field(
                'taxIssuePlace', 'Nơi cấp mã số thuế', 'Tax code issue place'),
            _Field('taxDependent', 'Giảm trừ gia cảnh', 'Tax dependent'),
            _Field('deductionFrom', 'Hiệu lực từ', 'Deduction starts',
                date: true),
            _Field('deductionTo', 'Hiệu lực đến', 'Deduction ends', date: true),
          ],
          vi: vi,
        ),
    ];
  }

  List<Widget> _recognitionCards(bool vi) {
    final recognition = _profile?.recognition;
    if (recognition == null) {
      return [
        _PanelNotice(
          icon: Icons.emoji_events_outlined,
          message:
              vi ? 'Chưa có dữ liệu ghi nhận.' : 'No recognition data yet.',
        ),
      ];
    }

    return [
      _RecognitionSummary(recognition: recognition, vi: vi),
      if (recognition.trend.isNotEmpty)
        _TrendCard(trend: recognition.trend, vi: vi),
      for (final note in recognition.notes)
        _ProfileCard(
          icon: Icons.favorite_border_rounded,
          title: note['sender'] ?? 'Thank You Note',
          subtitle: _displayDate(note['date'], vi),
          data: note,
          fields: const [_Field('description', 'Lời cảm ơn', 'Thank-you note')],
          vi: vi,
        ),
    ];
  }
}

String? _displayDate(String? value, bool vi) {
  final parsed = value == null ? null : DateTime.tryParse(value);
  return parsed == null
      ? value
      : DateFormat(vi ? 'dd/MM/yyyy' : 'MMM d, yyyy').format(parsed);
}

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({required this.personal, required this.vi});

  final Map<String, String> personal;
  final bool vi;

  @override
  Widget build(BuildContext context) {
    final name = personal['fullName'];
    final names = name?.trim().split(RegExp(r'\s+')) ?? const [];
    final initials = names.isEmpty
        ? null
        : [names.first, if (names.length > 1) names.last]
            .map((part) => part.characters.first.toUpperCase())
            .join();
    final theme = Theme.of(context);
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF123F33), Color(0xFF1A684A)],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -62,
            top: -75,
            child: Container(
              width: 240,
              height: 240,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white12, width: 36),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 27,
                  backgroundColor: _mint,
                  foregroundColor: const Color(0xFF123F33),
                  child: initials == null
                      ? const Icon(Icons.person_outline_rounded, size: 26)
                      : Text(initials, style: theme.textTheme.titleLarge),
                ),
                const SizedBox(height: 14),
                Text(
                  name ?? (vi ? 'Hồ sơ của tôi' : 'My profile'),
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                for (final key in ['position', 'department'])
                  if (personal[key] != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(personal[key]!,
                          style: const TextStyle(color: Color(0xFFE0F3E8))),
                    ),
                if (personal['employeeId'] != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 14),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: Colors.white12,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 6),
                        child: Text(
                          '${vi ? 'MSNV' : 'Employee ID'}  ${personal['employeeId']}',
                          style: const TextStyle(
                              color: Colors.white, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Field {
  const _Field(this.key, this.vi, this.en,
      {this.date = false, this.private = false});

  final String key;
  final String vi;
  final String en;
  final bool date;
  final bool private;
}

class _ProfileCard extends StatelessWidget {
  const _ProfileCard({
    required this.icon,
    required this.title,
    required this.data,
    required this.fields,
    required this.vi,
    this.subtitle,
    this.hideWhenEmpty = false,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final Map<String, String> data;
  final List<_Field> fields;
  final bool vi;
  final bool hideWhenEmpty;

  @override
  Widget build(BuildContext context) {
    final present =
        fields.where((field) => data.containsKey(field.key)).toList();
    if (hideWhenEmpty && present.isEmpty) return const SizedBox.shrink();
    return _Surface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SectionTitle(icon: icon, title: title, subtitle: subtitle),
          if (present.isNotEmpty) const SizedBox(height: 6),
          for (final field in present)
            _ProfileRow(
              key: ValueKey(field.key),
              field: field,
              value: _format(field, data[field.key]!),
              vi: vi,
            ),
        ],
      ),
    );
  }

  String _format(_Field field, String value) {
    if (field.date) return _displayDate(value, vi) ?? value;
    if (field.key != 'maritalStatus') return value;
    return switch (value.toLowerCase()) {
      'single' => vi ? 'Độc thân' : 'Single',
      'marr.' => vi ? 'Đã kết hôn' : 'Married',
      'div.' => vi ? 'Đã ly hôn' : 'Divorced',
      'sep.' => vi ? 'Ly thân' : 'Separated',
      'unknwn' => vi ? 'Khác' : 'Other',
      _ => value,
    };
  }
}

class _ProfileRow extends StatefulWidget {
  const _ProfileRow(
      {super.key, required this.field, required this.value, required this.vi});

  final _Field field;
  final String value;
  final bool vi;

  @override
  State<_ProfileRow> createState() => _ProfileRowState();
}

class _ProfileRowState extends State<_ProfileRow> {
  bool _visible = false;

  @override
  void didUpdateWidget(_ProfileRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) _visible = false;
  }

  @override
  Widget build(BuildContext context) {
    final field = widget.field;
    final label = widget.vi ? field.vi : field.en;
    final text = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final hidden = field.private && !_visible;

    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: text.bodySmall
                        ?.copyWith(color: colors.onSurfaceVariant)),
                const SizedBox(height: 3),
                Text(hidden ? '••••••••' : widget.value,
                    style:
                        text.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
              ],
            ),
          ),
          if (field.private)
            IconButton(
              tooltip: hidden
                  ? (widget.vi ? 'Hiện $label' : 'Show $label')
                  : (widget.vi ? 'Ẩn $label' : 'Hide $label'),
              onPressed: () => setState(() => _visible = !_visible),
              icon: Icon(
                  hidden
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  size: 20),
            ),
        ],
      ),
    );
  }
}

class _Surface extends StatelessWidget {
  const _Surface({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      color: colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: colors.outlineVariant),
      ),
      child: Padding(padding: const EdgeInsets.all(16), child: child),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.icon, required this.title, this.subtitle});

  final IconData icon;
  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Row(
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12), color: _mint),
          child: Icon(icon, size: 20, color: _green),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style:
                      text.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
              if (subtitle != null) Text(subtitle!, style: text.bodySmall),
            ],
          ),
        ),
      ],
    );
  }
}

class _RecognitionSummary extends StatelessWidget {
  const _RecognitionSummary({required this.recognition, required this.vi});

  final EmployeeRecognition recognition;
  final bool vi;

  @override
  Widget build(BuildContext context) {
    final from = _displayDate(recognition.from, vi);
    final to = _displayDate(recognition.to, vi);
    final format = NumberFormat.decimalPattern(vi ? 'vi' : 'en');
    return _Surface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SectionTitle(
            icon: Icons.emoji_events_outlined,
            title: vi ? 'Điểm ghi nhận' : 'Recognition points',
            subtitle: from != null && to != null ? '$from – $to' : null,
          ),
          const SizedBox(height: 14),
          for (final metric in {
            'Thank You Note': recognition.thankYou,
            vi ? 'Con Gấu' : 'Bear Feedback': recognition.bear,
            'Step Up Card': recognition.stepUp,
            vi ? 'Tổng điểm' : 'Total points': recognition.total,
          }.entries)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Row(
                children: [
                  Expanded(child: Text(metric.key)),
                  Text(format.format(metric.value),
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _TrendCard extends StatelessWidget {
  const _TrendCard({required this.trend, required this.vi});

  final Map<int, int> trend;
  final bool vi;

  @override
  Widget build(BuildContext context) {
    final max = trend.values.fold<int>(1, math.max);
    final text = Theme.of(context).textTheme;
    return _Surface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SectionTitle(
            icon: Icons.bar_chart_rounded,
            title: vi
                ? 'Ghi nhận nhận được theo tháng'
                : 'Recognition received by month',
          ),
          const SizedBox(height: 16),
          for (final entry in trend.entries)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  SizedBox(
                      width: 26,
                      child: Text('${entry.key}', style: text.bodySmall)),
                  Expanded(
                    child: LinearProgressIndicator(
                      value: entry.value / max,
                      color: _green,
                      backgroundColor: _mint,
                      minHeight: 5,
                      semanticsLabel:
                          vi ? 'Tháng ${entry.key}' : 'Month ${entry.key}',
                      semanticsValue: '${entry.value}',
                    ),
                  ),
                  SizedBox(
                    width: 34,
                    child: Text('${entry.value}',
                        textAlign: TextAlign.end, style: text.bodySmall),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _PanelNotice extends StatelessWidget {
  const _PanelNotice(
      {required this.icon,
      required this.message,
      this.action,
      this.actionLabel});

  final IconData icon;
  final String message;
  final VoidCallback? action;
  final String? actionLabel;

  @override
  Widget build(BuildContext context) {
    return _Surface(
      child: Column(
        children: [
          Icon(icon,
              size: 28, color: Theme.of(context).colorScheme.onSurfaceVariant),
          const SizedBox(height: 8),
          Text(message, textAlign: TextAlign.center),
          if (action != null)
            TextButton(onPressed: action, child: Text(actionLabel!)),
        ],
      ),
    );
  }
}

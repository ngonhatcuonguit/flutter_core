import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/scenario.dart';
import '../../core/ui.dart';

class EditorPage extends StatefulWidget {
  const EditorPage({super.key});
  @override
  State<EditorPage> createState() => _EditorPageState();
}

class _EditorPageState extends State<EditorPage> {
  final form = GlobalKey<FormState>();
  late final cubit = context.read<ScenarioCubit>();
  late final draft = cubit.state.draft();
  late final fields = <String, dynamic>{
    'balance': cubit.state.balance,
    'aliases': (draft['launcher']['aliases'] as List).join(', '),
  };
  bool writing = false;
  bool edited = false;
  List<Json> get recipients => (draft['recipients'] as List).cast<Json>();
  Json bank(Json p) =>
      (draft['banks'] as List).firstWhere((b) => b['id'] == p['bankId']);
  Json branch(Json p) => (bank(p)['branches'] as List).firstWhere(
    (b) => b['code'] == p['branchCode'],
  );

  Future<bool> confirm(String prompt, String action) async =>
      await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(prompt),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Hủy'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(action),
            ),
          ],
        ),
      ) ??
      false;

  Future<void> save({bool reset = false}) async {
    if (writing) return;
    FocusManager.instance.primaryFocus?.unfocus();
    if (reset) {
      if (!await confirm(
            'Thay toàn bộ thay đổi bằng dữ liệu mẫu?',
            'Khôi phục',
          ) ||
          !mounted) {
        return;
      }
    } else if (!form.currentState!.validate()) {
      warn('Kiểm tra lại các trường được đánh dấu đỏ.');
      return;
    }
    setState(() => writing = true);
    try {
      if (reset) {
        await cubit.save((await cubit.store.seed()).draft());
      } else {
        final aliases = (fields['aliases'] as String)
            .split(',')
            .map((item) => item.trim())
            .where((item) => item.isNotEmpty)
            .toSet()
            .toList();
        if (aliases.length > 12 || aliases.any((key) => key.length > 30)) {
          throw const FormatException(
            'Dùng tối đa 12 từ khóa, mỗi từ khóa tối đa 30 ký tự.',
          );
        }
        draft['launcher']['aliases'] = aliases;
        final statement = draft['statement'] as Json;
        final delta = (statement['entries'] as List).cast<Json>().fold<int>(
          0,
          (total, e) => total + Scenario.change(e),
        );
        statement['openingYen'] = (fields['balance'] as int) - delta;
        await cubit.save(draft);
      }
      if (!mounted) return;
      setState(() {
        edited = false;
        writing = false;
      });
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Đã lưu trên thiết bị'),
          duration: Duration(seconds: 1),
        ),
      );
    } on FormatException catch (e) {
      warn(e.message);
    } catch (_) {
      warn(
        'Không lưu được. Kiểm tra mã, số dư và dung lượng trống rồi thử lại.',
      );
    } finally {
      if (mounted && writing) setState(() => writing = false);
    }
  }

  void warn(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Widget field(
    Json group,
    String key,
    String title, {
    int? digits,
    int limit = 40,
    String? id,
    void Function(String previous, String value)? changed,
  }) {
    final number = group[key] is int;
    final numeric = number || digits != null;
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: TextFormField(
        key: ValueKey(id ?? key),
        initialValue: group[key].toString(),
        autocorrect: false,
        enableSuggestions: false,
        keyboardType: numeric ? TextInputType.number : TextInputType.text,
        inputFormatters: [
          if (numeric) japaneseDigits,
          if (numeric) FilteringTextInputFormatter.digitsOnly,
          LengthLimitingTextInputFormatter(digits ?? (number ? 9 : limit)),
        ],
        decoration: InputDecoration(
          labelText: title,
          border: const OutlineInputBorder(),
          isDense: true,
        ),
        validator: (input) {
          final value = input?.trim() ?? '';
          if (value.isEmpty && key != 'aliases') return 'Không được để trống';
          if ((key == 'from' || key == 'to') && !validDate(value)) {
            return 'Nhập ngày hợp lệ theo dạng YYYY-MM-DD';
          }
          if (digits != null && value.length != digits) {
            return 'Nhập đủ $digits chữ số';
          }
          if (key.endsWith('Bps') && int.parse(value) > 10000) {
            return 'Tối đa 10.000';
          }
          if (key == 'lastLogin' || key == 'at') {
            if (!RegExp(
                  r'^\d{4}-\d\d-\d\dT\d\d:\d\d:\d\d\+09:00$',
                ).hasMatch(value) ||
                !validJst(value)) {
              return 'VD 2026-04-10T10:05:00+09:00';
            }
          }
          return null;
        },
        onChanged: (value) {
          if (!edited) setState(() => edited = true);
          final old = group[key].toString();
          group[key] = number ? int.tryParse(value) ?? 0 : value.trim();
          changed?.call(old, value.trim());
        },
      ),
    );
  }

  Widget group(String title, List<Widget> fields, {bool open = false}) => Card(
    elevation: 0,
    margin: const EdgeInsets.only(bottom: 10),
    color: Colors.white,
    clipBehavior: Clip.antiAlias,
    child: ExpansionTile(
      maintainState: true,
      initiallyExpanded: open,
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 18),
      children: fields,
    ),
  );

  Widget branchField(Json person, String prefix) {
    final location = branch(person);
    return field(
      location,
      'code',
      'Mã chi nhánh',
      id: '$prefix-branch',
      digits: 3,
      changed: (old, next) {
        for (final item in [draft['owner'], ...recipients]) {
          if (item['bankId'] == person['bankId'] && item['branchCode'] == old) {
            item['branchCode'] = next;
          }
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final owner = draft['owner'] as Json;
    final home = draft['home'] as Json;
    final exercise = draft['exercise'] as Json;
    final target = recipients.firstWhere(
      (r) => r['id'] == exercise['recipientId'],
    );
    final entries = (draft['statement']['entries'] as List).cast<Json>();
    final oldRecipients = recipients.where(
      (r) => draft['recentIds'].contains(r['id']),
    );
    final others = (draft['banks'] as List).cast<Json>().where(
      (b) =>
          b['id'] != target['bankId'] &&
          !oldRecipients.any((r) => r['bankId'] == b['id']),
    );
    return PopScope(
      canPop: !edited && !writing,
      onPopInvokedWithResult: (popped, _) async {
        if (popped || writing) return;
        if (await confirm('Bỏ thay đổi chưa lưu?', 'Bỏ thay đổi') &&
            context.mounted) {
          Navigator.pop(context);
        }
      },
      child: Scaffold(
        backgroundColor: panel,
        appBar: AppBar(
          title: const Text(
            'Cấu hình demo',
            style: TextStyle(fontSize: 19, fontWeight: FontWeight.w600),
          ),
        ),
        bottomNavigationBar: Material(
          color: Colors.white,
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: ActionButton(
                writing ? 'Đang lưu…' : 'Lưu và bắt đầu',
                writing ? null : () => save(),
                key: const Key('save-settings'),
              ),
            ),
          ),
        ),
        body: AbsorbPointer(
          absorbing: writing,
          child: Form(
            key: form,
            child: SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Chỉ dùng tên và số liệu hư cấu. Cấu hình này được lưu riêng trên thiết bị.',
                    style: jp(14, color: navy),
                  ),
                  const SizedBox(height: 14),
                  group('Tài khoản và số dư', [
                    field(owner, 'displayName', 'Tên hiển thị'),
                    field(owner, 'senderKana', 'Tên người gửi (kana)'),
                    field(
                      owner,
                      'accountNumber',
                      'Số tài khoản mẫu',
                      digits: 7,
                    ),
                    field(fields, 'balance', 'Số dư cuối (JPY)'),
                    const SizedBox(height: 8),
                    Text(
                      'Số dư đầu kỳ sẽ tự điều chỉnh để khớp với sao kê.',
                      style: jp(12, color: muted),
                    ),
                    field(bank(owner), 'code', 'Mã ngân hàng', digits: 4),
                    field(
                      branch(owner),
                      'name',
                      'Tên chi nhánh',
                      id: 'owner-branch-name',
                      limit: 28,
                    ),
                    branchField(owner, 'owner'),
                    field(owner, 'lastLogin', 'Lần đăng nhập trước (giờ Nhật)'),
                  ], open: true),
                  group('Màn hình chính', [
                    field(
                      draft['launcher'],
                      'displayName',
                      'Tên dưới icon',
                      id: 'launcher-name',
                      limit: 18,
                    ),
                    field(
                      fields,
                      'aliases',
                      'Từ khóa, phân cách bằng dấu phẩy',
                      limit: 380,
                    ),
                    field(home, 'banner', 'Nội dung banner', limit: 80),
                    field(
                      home,
                      'versionLabel',
                      'Phiên bản hiển thị',
                      limit: 20,
                    ),
                    field(
                      owner,
                      'accountLabel',
                      'Loại tài khoản hiển thị',
                      limit: 16,
                    ),
                    field(home, 'domesticRateBps', 'Lãi suất JPY (40 = 0,4%)'),
                    field(
                      home,
                      'foreignRateBps',
                      'Lãi suất ngoại tệ (200 = 2%)',
                    ),
                    field(home, 'points', 'Điểm'),
                  ]),
                  group('Sao kê mẫu', [
                    field(
                      draft['statement'],
                      'from',
                      'Từ ngày (YYYY-MM-DD)',
                      limit: 10,
                    ),
                    field(
                      draft['statement'],
                      'to',
                      'Đến ngày (YYYY-MM-DD)',
                      limit: 10,
                    ),
                    for (final (i, row) in entries.indexed) ...[
                      const SizedBox(height: 12),
                      Text(
                        const {
                          'credit': 'Tiền vào',
                          'debit': 'Tiền ra',
                          'fee': 'Phí',
                        }[row['kind']]!,
                      ),
                      field(
                        row,
                        'label',
                        'Nội dung',
                        id: 'label-$i',
                        limit: 45,
                      ),
                      field(row, 'amountYen', 'Số tiền (JPY)', id: 'amount-$i'),
                      field(row, 'at', 'Thời điểm (giờ Nhật)', id: 'time-$i'),
                      field(
                        row,
                        'ref',
                        'Mã giao dịch',
                        id: 'ref-$i',
                        limit: 18,
                      ),
                    ],
                  ]),
                  group('Người nhận và bài tập', [
                    field(
                      bank(target),
                      'name',
                      'Ngân hàng mẫu',
                      limit: 28,
                      id: 'recipient-bank',
                    ),
                    field(
                      branch(target),
                      'name',
                      'Chi nhánh',
                      limit: 28,
                      id: 'recipient-branch-name',
                    ),
                    branchField(target, 'recipient'),
                    field(
                      target,
                      'accountNumber',
                      'Tài khoản mẫu',
                      digits: 7,
                      id: 'recipient-account',
                    ),
                    field(target, 'nameKana', 'Tên người nhận'),
                    field(exercise, 'suggestedYen', 'Số tiền gợi ý (JPY)'),
                    field(exercise, 'dateLabel', 'Ngày chuyển', limit: 20),
                    field(
                      exercise,
                      'errorTitle',
                      'Tiêu đề cảnh báo',
                      limit: 50,
                    ),
                    field(
                      exercise,
                      'errorMessage',
                      'Nội dung cảnh báo',
                      limit: 180,
                    ),
                  ]),
                  for (final r in oldRecipients)
                    group('Lịch sử người nhận', [
                      field(r, 'nameKana', 'Tên người nhận cũ', id: 'old-name'),
                      field(
                        bank(r),
                        'name',
                        'Ngân hàng',
                        id: 'old-bank',
                        limit: 28,
                      ),
                      field(
                        branch(r),
                        'name',
                        'Chi nhánh',
                        id: 'old-branch-name',
                        limit: 28,
                      ),
                      branchField(r, 'old'),
                      field(
                        r,
                        'accountNumber',
                        'Số tài khoản mẫu',
                        id: 'old-number',
                        digits: 7,
                      ),
                    ]),
                  group('Các ngân hàng còn lại', [
                    for (final b in others) ...[
                      field(
                        b,
                        'name',
                        'Ngân hàng ${b["id"]}',
                        id: 'bank-${b["id"]}',
                        limit: 28,
                      ),
                      for (final location in b['branches'])
                        field(
                          location,
                          'name',
                          'Tên chi nhánh',
                          id: 'branch-${b["id"]}-${location["code"]}',
                          limit: 28,
                        ),
                    ],
                  ]),
                  TextButton(
                    onPressed: () => save(reset: true),
                    child: const Text('Khôi phục dữ liệu mẫu'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:it_feedback_app/category.dart';
import 'package:it_feedback_app/category_repository.dart';
import 'package:it_feedback_app/feedback_item.dart';
import 'package:it_feedback_app/feedback_reply.dart';
import 'package:it_feedback_app/feedback_reply_repository.dart';
import 'package:it_feedback_app/feedback_repository.dart';
import 'package:it_feedback_app/helper.dart';
import 'package:it_feedback_app/session_helper.dart';
import 'package:it_feedback_app/status.dart';
import 'package:it_feedback_app/status_repository.dart';
import 'package:it_feedback_app/sub_category.dart';
import 'package:it_feedback_app/sub_category_repository.dart';

class HomePage extends StatefulWidget {
  final String title;
  const HomePage({super.key, required this.title});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String? _memberId;
  String? _role;
  String? _email;
  String? _fullName;
  int? _categoryId;
  int? _statusFilterId;
  final Set<int> _selected = {};
  List<Category> _categories = [];
  List<SubCategory> _subCategories = [];
  List<Status> _statuses = [];
  List<FeedbackItem> _feedbacks = [];

  bool get _isFaculty => _role == 'admin' || _role == 'lecturer';

  Future<void> _loadFeedbacks() async {
    List<FeedbackItem> data;
    if (_selected.isNotEmpty) {
      data = await FeedbackRepository.getFeedbacksBySubCategories(
        _selected.toList(),
      );
    } else if (_categoryId != null) {
      data = await FeedbackRepository.getFeedbacksByCategory(_categoryId!);
    } else {
      data = await FeedbackRepository.getFeedbacks();
    }
    if (_statusFilterId != null) {
      data = data.where((item) => item.statusId == _statusFilterId).toList();
    }
    if (!mounted) return;
    setState(() {
      _feedbacks = data;
    });
  }

  Future<void> _loadCategories() async {
    var data = await CategoryRepository.getCategories();
    if (!mounted) return;
    setState(() {
      _categories = data;
    });
  }

  Future<void> _loadStatuses() async {
    var data = await StatusRepository.getStatuses();
    if (!mounted) return;
    setState(() {
      _statuses = data;
    });
  }

  Future<void> _loadSubCategories() async {
    List<SubCategory> data = _categoryId == null
        ? await SubCategoryRepository.getSubCategories()
        : await SubCategoryRepository.getSubCategoriesByCategory(_categoryId!);
    if (!mounted) return;
    setState(() {
      _subCategories = data;
    });
  }

  Future<void> _loadData() async {
    String? mid = await SessionHelper.memberId;
    String? role = await SessionHelper.role;
    String? eml = await SessionHelper.email;
    String? name = await SessionHelper.fullName;
    if (!mounted) return;
    setState(() {
      _memberId = mid;
      _role = role;
      _email = eml;
      _fullName = name;
    });
  }

  @override
  void initState() {
    super.initState();
    _loadData();
    _loadCategories();
    _loadSubCategories();
    _loadStatuses();
    _loadFeedbacks();
  }

  Color _statusColor(int statusId) {
    switch (statusId) {
      case 0:
        return Colors.red.shade700;
      case 1:
        return Colors.orange.shade800;
      case 2:
        return Colors.blue.shade700;
      case 3:
        return Colors.purple.shade700;
      case 4:
        return Colors.green.shade700;
      default:
        return Colors.grey.shade700;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Image.asset(
            'assets/it_logo.png',
            errorBuilder: (context, error, stackTrace) =>
                const Icon(Icons.school),
          ),
        ),
        title: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              Padding(
                padding: const EdgeInsets.only(right: 12.0),
                child: Text(
                  widget.title,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              ..._categories.map((p) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: FilterChip(
                    label: Text(p.name),
                    avatar: Image.asset(
                      'assets/categories/${p.icon}',
                      errorBuilder: (context, error, stackTrace) =>
                          const Icon(Icons.category, size: 18),
                    ),
                    selected:
                        _categoryId != null && _categoryId == int.parse(p.id),
                    onSelected: (bool val) {
                      setState(() {
                        if (val) {
                          _categoryId = int.parse(p.id);
                        } else {
                          _categoryId = null;
                        }
                        _selected.clear();
                      });
                      _loadSubCategories();
                      _loadFeedbacks();
                    },
                  ),
                );
              }),
            ],
          ),
        ),
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            color: Colors.blue.shade50,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 12,
              runSpacing: 8,
              children: [
                Text(
                  _memberId == null
                      ? 'Chào mừng bạn đến Cổng tiếp nhận ý kiến Sinh viên Khoa CNTT'
                      : 'Xin chào: ${_fullName ?? _email ?? ''} (${_role ?? ''})',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    if (_memberId == null) ...[
                      ElevatedButton.icon(
                        onPressed: _onLogin,
                        icon: const Icon(Icons.login, size: 18),
                        label: const Text('Đăng nhập (SV / Khoa CNTT)'),
                      ),
                      ElevatedButton.icon(
                        onPressed: _onRegister,
                        icon: const Icon(Icons.person_add, size: 18),
                        label: const Text('Đăng ký SV'),
                      ),
                    ] else ...[
                      if (_isFaculty)
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.indigo.shade700,
                            foregroundColor: Colors.white,
                          ),
                          onPressed: _onManageFeedback,
                          icon: const Icon(Icons.fact_check, size: 18),
                          label: const Text('Bảng Tiếp nhận & Phản hồi Khoa'),
                        ),
                      ElevatedButton.icon(
                        onPressed: _onMyFeedback,
                        icon: const Icon(Icons.assignment_ind, size: 18),
                        label: const Text('Ý kiến của tôi'),
                      ),
                      ElevatedButton.icon(
                        onPressed: _onLogout,
                        icon: const Icon(Icons.logout, size: 18),
                        label: const Text('Đăng xuất'),
                      ),
                    ],
                    ElevatedButton.icon(
                      onPressed: _onCreateFeedback,
                      icon: const Icon(Icons.send, size: 18),
                      label: const Text('Gửi ý kiến lên Khoa'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
            child: Wrap(
              spacing: 8,
              runSpacing: 6,
              children: _subCategories.map((p) {
                return FilterChip(
                  label: Text(p.name),
                  avatar: const Icon(Icons.topic, size: 18),
                  selected: _selected.contains(int.parse(p.id)),
                  onSelected: (val) {
                    setState(() {
                      if (val) {
                        _selected.add(int.parse(p.id));
                      } else {
                        _selected.remove(int.parse(p.id));
                      }
                    });
                    _loadFeedbacks();
                  },
                );
              }).toList(),
            ),
          ),
          if (_statuses.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 2, 12, 6),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    const Text(
                      'Tiến độ tiếp nhận: ',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(right: 6.0),
                      child: FilterChip(
                        label: const Text('Tất cả'),
                        selected: _statusFilterId == null,
                        onSelected: (_) {
                          setState(() {
                            _statusFilterId = null;
                          });
                          _loadFeedbacks();
                        },
                      ),
                    ),
                    ..._statuses.map((st) {
                      return Padding(
                        padding: const EdgeInsets.only(right: 6.0),
                        child: FilterChip(
                          label: Text(st.name),
                          selected: _statusFilterId == st.id,
                          onSelected: (val) {
                            setState(() {
                              _statusFilterId = val ? st.id : null;
                            });
                            _loadFeedbacks();
                          },
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ),
          Expanded(
            child: _feedbacks.isEmpty
                ? const Center(
                    child: Text('Chưa có ý kiến nào phù hợp bộ lọc hiện tại.'),
                  )
                : GridView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: _feedbacks.length,
                    gridDelegate:
                        const SliverGridDelegateWithMaxCrossAxisExtent(
                          maxCrossAxisExtent: 500,
                          mainAxisExtent: 285,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                        ),
                    itemBuilder: (context, index) {
                      FeedbackItem item = _feedbacks[index];
                      bool hasReply =
                          item.latestReply != null &&
                          item.latestReply!.trim().isNotEmpty;
                      return Card(
                        elevation: 2,
                        child: Padding(
                          padding: const EdgeInsets.all(12.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Image.asset(
                                    'assets/categories/${item.categoryIcon ?? 'training.png'}',
                                    width: 24,
                                    height: 24,
                                    errorBuilder:
                                        (context, error, stackTrace) =>
                                            const Icon(Icons.forum, size: 20),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      '${item.categoryName ?? ''} • ${item.subCategoryName ?? ''}',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey.shade700,
                                        fontWeight: FontWeight.w600,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: _statusColor(
                                        item.statusId,
                                      ).withValues(alpha: 0.12),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      item.statusName ?? '',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        color: _statusColor(item.statusId),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                item.title,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Expanded(
                                child: Text(
                                  item.content,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(color: Colors.grey.shade800),
                                ),
                              ),
                              Container(
                                width: double.infinity,
                                margin: const EdgeInsets.symmetric(vertical: 6),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: hasReply
                                      ? Colors.green.shade50
                                      : Colors.orange.shade50,
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(
                                    color: hasReply
                                        ? Colors.green.shade200
                                        : Colors.orange.shade200,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      hasReply
                                          ? Icons.verified_user
                                          : Icons.hourglass_bottom,
                                      size: 16,
                                      color: hasReply
                                          ? Colors.green.shade800
                                          : Colors.orange.shade800,
                                    ),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: Text(
                                        hasReply
                                            ? 'Phản hồi Khoa: ${item.latestReply}'
                                            : 'Tiến độ: ${item.statusName ?? 'Chờ tiếp nhận'} (Chưa có phản hồi)',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: hasReply
                                              ? Colors.green.shade900
                                              : Colors.orange.shade900,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      '${item.senderDisplay}\n${Helper.formatDate(item.createdAt)} • ${item.replyCount} phản hồi',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey.shade600,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  if (_isFaculty) ...[
                                    ElevatedButton.icon(
                                      onPressed: () => _onQuickProcess(item),
                                      icon: const Icon(
                                        Icons.edit_note,
                                        size: 16,
                                      ),
                                      label: const Text('Phản hồi'),
                                    ),
                                    const SizedBox(width: 6),
                                  ],
                                  ElevatedButton.icon(
                                    onPressed: () => _onDetails(item.id!),
                                    label: const Text('Chi tiết'),
                                    icon: const Icon(Icons.details, size: 18),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      endDrawer: Drawer(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Menu Hệ Thống Khoa CNTT',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const Divider(),
                if (_memberId == null) ...[
                  ElevatedButton.icon(
                    onPressed: _onLogin,
                    label: const Text('Đăng nhập'),
                    icon: const Icon(Icons.login),
                  ),
                  const SizedBox(height: 8),
                  ElevatedButton.icon(
                    onPressed: _onRegister,
                    label: const Text('Đăng ký Sinh viên'),
                    icon: const Icon(Icons.person_add),
                  ),
                ] else ...[
                  Text(
                    'Tài khoản: ${_email ?? ''}',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  Text('Vai trò: ${_role ?? ''}'),
                  const SizedBox(height: 12),
                  ElevatedButton.icon(
                    onPressed: _onCreateFeedback,
                    label: const Text('Gửi ý kiến mới'),
                    icon: const Icon(Icons.rate_review),
                  ),
                  const SizedBox(height: 8),
                  ElevatedButton.icon(
                    onPressed: _onMyFeedback,
                    label: const Text('Ý kiến của tôi'),
                    icon: const Icon(Icons.assignment_ind),
                  ),
                  if (_isFaculty) ...[
                    const SizedBox(height: 8),
                    ElevatedButton.icon(
                      onPressed: _onManageFeedback,
                      label: const Text('Tiếp nhận & Phản hồi'),
                      icon: const Icon(Icons.fact_check),
                    ),
                  ],
                  if (_role == 'admin') ...[
                    const SizedBox(height: 8),
                    ElevatedButton.icon(
                      onPressed: _onMember,
                      label: const Text('Quản lý Thành viên'),
                      icon: const Icon(Icons.people),
                    ),
                    const SizedBox(height: 8),
                    ElevatedButton.icon(
                      onPressed: _onRole,
                      label: const Text('Danh mục Vai trò'),
                      icon: const Icon(Icons.badge),
                    ),
                  ],
                  const SizedBox(height: 8),
                  ElevatedButton.icon(
                    onPressed: _onProfile,
                    label: const Text('Hồ sơ cá nhân'),
                    icon: const Icon(Icons.account_circle),
                  ),
                  const SizedBox(height: 8),
                  ElevatedButton.icon(
                    onPressed: _onLogout,
                    label: const Text('Đăng xuất'),
                    icon: const Icon(Icons.logout),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _onQuickProcess(FeedbackItem item) async {
    int selectedStatus = item.statusId;
    final replyCtrl = TextEditingController();

    var saved = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: Text('Tiếp nhận & Phản hồi ý kiến #${item.id}'),
          content: SingleChildScrollView(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    item.title,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(8),
                    color: Colors.grey.shade100,
                    child: Text(item.content),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<int>(
                    initialValue: selectedStatus,
                    decoration: const InputDecoration(
                      labelText: 'Trạng thái tiếp nhận / xử lý',
                      border: OutlineInputBorder(),
                    ),
                    items: _statuses.map((s) {
                      return DropdownMenuItem<int>(
                        value: s.id,
                        child: Text(s.name),
                      );
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) selectedStatus = val;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: replyCtrl,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Nội dung phản hồi chính thức từ Khoa CNTT',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            ElevatedButton.icon(
              onPressed: () => Navigator.pop(ctx, false),
              icon: const Icon(Icons.cancel),
              label: const Text('Hủy'),
            ),
            ElevatedButton.icon(
              onPressed: () async {
                String replyText = replyCtrl.text.trim();
                int finalStatus = selectedStatus;
                if (replyText.isNotEmpty && finalStatus == 1) {
                  finalStatus = 4;
                }
                await FeedbackRepository.updateStatus(item.id!, finalStatus);
                if (replyText.isNotEmpty && _memberId != null) {
                  await FeedbackReplyRepository.add(
                    FeedbackReply(
                      feedbackId: item.id!,
                      memberId: _memberId!,
                      replyContent: replyText,
                    ),
                  );
                }
                if (!ctx.mounted) return;
                Navigator.pop(ctx, true);
              },
              icon: const Icon(Icons.save),
              label: const Text('Lưu phản hồi'),
            ),
          ],
        );
      },
    );

    replyCtrl.dispose();

    if (saved == true) {
      if (!mounted) return;
      showMessage(context, 'Đã cập nhật tiếp nhận & phản hồi thành công');
      await _loadFeedbacks();
    }
  }

  void _onCreateFeedback() async {
    if (_memberId == null) {
      showMessage(context, 'Vui lòng đăng nhập để gửi ý kiến lên Khoa CNTT');
      var loggedIn = await Navigator.pushNamed(context, '/login');
      if (loggedIn == true) {
        await _loadData();
      }
      return;
    }
    var created = await Navigator.pushNamed(context, '/create-feedback');
    if (created == true) {
      await _loadFeedbacks();
    }
  }

  void _onMyFeedback() async {
    await Navigator.pushNamed(context, '/my-feedback');
    await _loadFeedbacks();
  }

  void _onManageFeedback() async {
    await Navigator.pushNamed(context, '/manage-feedback');
    await _loadFeedbacks();
  }

  void _onDetails(int id) async {
    await Navigator.pushNamed(context, '/details', arguments: id);
    await _loadFeedbacks();
  }

  void _onLogin() async {
    var result = await Navigator.pushNamed(context, '/login');
    if (result == true) {
      await _loadData();
      await _loadFeedbacks();
    }
  }

  void _onRegister() async {
    await Navigator.pushNamed(context, '/register');
  }

  void _onProfile() async {
    await Navigator.pushNamed(context, '/profile');
  }

  void _onMember() async {
    await Navigator.pushNamed(context, '/member');
  }

  void _onRole() async {
    await Navigator.pushNamed(context, '/role');
  }

  void _onLogout() async {
    await SessionHelper.delete();
    if (!mounted) return;
    setState(() {
      _memberId = null;
      _role = null;
      _email = null;
      _fullName = null;
    });
    showMessage(context, 'Đã đăng xuất');
  }
}

import 'package:flutter/material.dart';
import 'package:it_feedback_app/category.dart';
import 'package:it_feedback_app/category_repository.dart';
import 'package:it_feedback_app/feedback_item.dart';
import 'package:it_feedback_app/feedback_repository.dart';
import 'package:it_feedback_app/helper.dart';
import 'package:it_feedback_app/session_helper.dart';
import 'package:it_feedback_app/sub_category.dart';
import 'package:it_feedback_app/sub_category_repository.dart';

class CreateFeedbackPage extends StatefulWidget {
  final String title;
  const CreateFeedbackPage({super.key, required this.title});

  @override
  State<CreateFeedbackPage> createState() => _CreateFeedbackPageState();
}

class _CreateFeedbackPageState extends State<CreateFeedbackPage> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  final TextEditingController _contentController = TextEditingController();

  List<Category> _categories = [];
  List<SubCategory> _subCategories = [];
  int? _categoryId;
  int? _subCategoryId;
  String _priority = 'Bình thường';
  bool _isAnonymous = false;
  String? _error;

  final List<String> _priorities = ['Bình thường', 'Quan trọng', 'Khẩn cấp'];

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _locationController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  Future<void> _loadCategories() async {
    var cats = await CategoryRepository.getCategories();
    if (!mounted) return;
    int? firstCatId = cats.isNotEmpty ? int.parse(cats.first.id) : null;
    setState(() {
      _categories = cats;
      _categoryId = firstCatId;
    });
    if (firstCatId != null) {
      await _loadSubCategories(firstCatId);
    }
  }

  Future<void> _loadSubCategories(int catId) async {
    var subs = await SubCategoryRepository.getSubCategoriesByCategory(catId);
    if (!mounted) return;
    setState(() {
      _subCategories = subs;
      _subCategoryId = subs.isNotEmpty ? int.parse(subs.first.id) : null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Form(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DropdownButtonFormField<int>(
                    key: ValueKey('cat_$_categoryId'),
                    initialValue: _categoryId,
                    decoration: const InputDecoration(
                      labelText: 'Lĩnh vực góp ý',
                      border: OutlineInputBorder(),
                    ),
                    items: _categories.map((c) {
                      return DropdownMenuItem<int>(
                        value: int.parse(c.id),
                        child: Text(c.name),
                      );
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) {
                        setState(() {
                          _categoryId = val;
                        });
                        _loadSubCategories(val);
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<int>(
                    key: ValueKey('sub_$_subCategoryId'),
                    initialValue: _subCategoryId,
                    decoration: const InputDecoration(
                      labelText: 'Chủ đề chi tiết',
                      border: OutlineInputBorder(),
                    ),
                    items: _subCategories.map((s) {
                      return DropdownMenuItem<int>(
                        value: int.parse(s.id),
                        child: Text(s.name),
                      );
                    }).toList(),
                    onChanged: (val) {
                      setState(() {
                        _subCategoryId = val;
                      });
                    },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: _priority,
                    decoration: const InputDecoration(
                      labelText: 'Mức độ ưu tiên',
                      border: OutlineInputBorder(),
                    ),
                    items: _priorities.map((p) {
                      return DropdownMenuItem<String>(value: p, child: Text(p));
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) {
                        setState(() {
                          _priority = val;
                        });
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _titleController,
                    decoration: const InputDecoration(
                      labelText: 'Tiêu đề ý kiến / kiến nghị',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _locationController,
                    decoration: const InputDecoration(
                      labelText:
                          'Phòng máy / Giảng đường / Học phần liên quan (Tùy chọn)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _contentController,
                    maxLines: 5,
                    decoration: const InputDecoration(
                      labelText: 'Nội dung chi tiết gửi Khoa CNTT',
                      border: OutlineInputBorder(),
                      alignLabelWithHint: true,
                    ),
                  ),
                  const SizedBox(height: 8),
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    value: _isAnonymous,
                    title: const Text(
                      'Ẩn danh tên sinh viên trên bảng tin chung',
                    ),
                    onChanged: (val) {
                      setState(() {
                        _isAnonymous = val ?? false;
                      });
                    },
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ElevatedButton.icon(
                        onPressed: () => Navigator.pop(context, false),
                        label: const Text('Hủy'),
                        icon: const Icon(Icons.cancel),
                      ),
                      const SizedBox(width: 16),
                      ElevatedButton.icon(
                        onPressed: _onSubmit,
                        label: const Text('Gửi ý kiến'),
                        icon: const Icon(Icons.send),
                      ),
                    ],
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      _error!,
                      style: const TextStyle(color: Colors.red),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _onSubmit() async {
    String? memberId = await SessionHelper.memberId;
    if (memberId == null) {
      if (!mounted) return;
      setState(() {
        _error = 'Vui lòng đăng nhập trước khi gửi ý kiến';
      });
      return;
    }

    String title = _titleController.text.trim();
    String content = _contentController.text.trim();

    if (_subCategoryId == null || title.isEmpty || content.isEmpty) {
      setState(() {
        _error = 'Vui lòng chọn chủ đề và nhập đầy đủ Tiêu đề, Nội dung';
      });
      return;
    }

    try {
      FeedbackItem obj = FeedbackItem(
        memberId: memberId,
        subCategoryId: _subCategoryId!,
        statusId: 1, // Chờ tiếp nhận
        title: title,
        content: content,
        location: _locationController.text.trim(),
        priority: _priority,
        isAnonymous: _isAnonymous ? 1 : 0,
      );

      int ret = await FeedbackRepository.add(obj);
      if (!mounted) return;
      if (ret > 0) {
        showMessage(context, 'Đã gửi ý kiến lên Khoa CNTT thành công');
        Navigator.pop(context, true);
      } else {
        setState(() {
          _error = 'Gửi ý kiến thất bại ($ret)';
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Lỗi khi gửi ý kiến: $e';
      });
    }
  }
}

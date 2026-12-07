import 'package:flutter/material.dart';
import 'package:it_feedback_app/feedback_item.dart';
import 'package:it_feedback_app/feedback_repository.dart';
import 'package:it_feedback_app/helper.dart';
import 'package:it_feedback_app/session_helper.dart';

class MyFeedbackPage extends StatefulWidget {
  final String title;
  const MyFeedbackPage({super.key, required this.title});

  @override
  State<MyFeedbackPage> createState() => _MyFeedbackPageState();
}

class _MyFeedbackPageState extends State<MyFeedbackPage> {
  List<FeedbackItem> _myFeedbacks = [];
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadMyFeedbacks();
  }

  Future<void> _loadMyFeedbacks() async {
    String? memberId = await SessionHelper.memberId;
    if (memberId != null) {
      var data = await FeedbackRepository.getFeedbacksByMember(memberId);
      if (!mounted) return;
      setState(() {
        _myFeedbacks = data;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: SingleChildScrollView(
        scrollDirection: Axis.vertical,
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ElevatedButton.icon(
              onPressed: _onCreateNew,
              icon: const Icon(Icons.add),
              label: const Text('Gửi ý kiến mới lên Khoa CNTT'),
            ),
            const SizedBox(height: 12),
            if (_error != null) ...[
              Text(_error!, style: const TextStyle(color: Colors.red)),
              const SizedBox(height: 8),
            ],
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: _loadTable(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _loadTable() {
    if (_myFeedbacks.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 24.0),
        child: Text('Bạn chưa gửi ý kiến nào lên Khoa CNTT.'),
      );
    }

    return DataTable(
      columns: const [
        DataColumn(label: Text('Mã')),
        DataColumn(label: Text('Tiêu đề ý kiến')),
        DataColumn(label: Text('Chủ đề')),
        DataColumn(label: Text('Mức độ')),
        DataColumn(label: Text('Ngày gửi')),
        DataColumn(label: Text('Trạng thái')),
        DataColumn(label: Text('Phản hồi')),
        DataColumn(label: Text('Thao tác')),
      ],
      rows: _myFeedbacks.map((FeedbackItem item) {
        return DataRow(
          cells: [
            DataCell(Text('#${item.id}')),
            DataCell(
              SizedBox(
                width: 240,
                child: Text(item.title, overflow: TextOverflow.ellipsis),
              ),
            ),
            DataCell(Text(item.subCategoryName ?? '')),
            DataCell(Text(item.priority)),
            DataCell(Text(Helper.formatDate(item.createdAt))),
            DataCell(Text(item.statusName ?? '')),
            DataCell(Text('${item.replyCount}')),
            DataCell(
              Row(
                children: [
                  ElevatedButton.icon(
                    onPressed: () => _onDetails(item.id!),
                    label: const Text('Xem'),
                    icon: const Icon(Icons.visibility, size: 16),
                  ),
                  if (item.statusId == 1) ...[
                    const SizedBox(width: 8),
                    ElevatedButton.icon(
                      onPressed: () => _onEdit(item),
                      label: const Text('Sửa'),
                      icon: const Icon(Icons.edit, size: 16),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton.icon(
                      onPressed: () => _onDelete(item.id!),
                      label: const Text('Rút lại'),
                      icon: const Icon(Icons.delete, size: 16),
                    ),
                  ],
                ],
              ),
            ),
          ],
        );
      }).toList(),
    );
  }

  void _onCreateNew() async {
    var created = await Navigator.pushNamed(context, '/create-feedback');
    if (created == true) {
      await _loadMyFeedbacks();
    }
  }

  void _onDetails(int id) async {
    await Navigator.pushNamed(context, '/details', arguments: id);
    await _loadMyFeedbacks();
  }

  void _onEdit(FeedbackItem item) async {
    final titleCtrl = TextEditingController(text: item.title);
    final locationCtrl = TextEditingController(text: item.location ?? '');
    final contentCtrl = TextEditingController(text: item.content);
    String priority = item.priority;

    var updated = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: Text('Chỉnh sửa ý kiến #${item.id}'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: titleCtrl,
                  decoration: const InputDecoration(labelText: 'Tiêu đề'),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: locationCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Phòng / Học phần',
                  ),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  initialValue: priority,
                  decoration: const InputDecoration(labelText: 'Mức độ'),
                  items: const ['Bình thường', 'Quan trọng', 'Khẩn cấp']
                      .map((p) => DropdownMenuItem(value: p, child: Text(p)))
                      .toList(),
                  onChanged: (val) {
                    if (val != null) priority = val;
                  },
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: contentCtrl,
                  maxLines: 4,
                  decoration: const InputDecoration(labelText: 'Nội dung'),
                ),
              ],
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
                int ret = await FeedbackRepository.updateContent(
                  id: item.id!,
                  title: titleCtrl.text.trim(),
                  content: contentCtrl.text.trim(),
                  location: locationCtrl.text.trim(),
                  priority: priority,
                );
                if (!ctx.mounted) return;
                Navigator.pop(ctx, ret > 0);
              },
              icon: const Icon(Icons.save),
              label: const Text('Lưu'),
            ),
          ],
        );
      },
    );

    titleCtrl.dispose();
    locationCtrl.dispose();
    contentCtrl.dispose();

    if (updated == true) {
      if (!mounted) return;
      showMessage(context, 'Cập nhật ý kiến thành công');
      await _loadMyFeedbacks();
    }
  }

  void _onDelete(int id) async {
    int ret = await FeedbackRepository.delete(id);
    if (!mounted) return;
    if (ret > 0) {
      setState(() {
        _error = null;
      });
      showMessage(context, 'Đã rút lại ý kiến #$id thành công');
      await _loadMyFeedbacks();
    } else {
      setState(() {
        _error = 'Xóa ý kiến #$id thất bại ($ret)';
      });
    }
  }
}

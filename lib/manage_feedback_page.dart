import 'package:flutter/material.dart';
import 'package:it_feedback_app/feedback_item.dart';
import 'package:it_feedback_app/feedback_reply.dart';
import 'package:it_feedback_app/feedback_reply_repository.dart';
import 'package:it_feedback_app/feedback_repository.dart';
import 'package:it_feedback_app/helper.dart';
import 'package:it_feedback_app/session_helper.dart';
import 'package:it_feedback_app/status.dart';
import 'package:it_feedback_app/status_repository.dart';

class ManageFeedbackPage extends StatefulWidget {
  final String title;
  const ManageFeedbackPage({super.key, required this.title});

  @override
  State<ManageFeedbackPage> createState() => _ManageFeedbackPageState();
}

class _ManageFeedbackPageState extends State<ManageFeedbackPage> {
  List<FeedbackItem> _feedbacks = [];
  List<FeedbackReply> _replies = [];
  List<Status> _statuses = [];
  int? _filterStatusId;
  int? _id;
  int? _statusId;
  String? _error;

  void _loadFeedbacks() async {
    List<FeedbackItem> data = _filterStatusId == null
        ? await FeedbackRepository.getFeedbacks()
        : await FeedbackRepository.getFeedbacksByStatus(_filterStatusId!);
    if (!mounted) return;
    setState(() {
      _feedbacks = data;
    });
  }

  Future<void> _loadReplies() async {
    if (_id != null) {
      var data = await FeedbackReplyRepository.getRepliesByFeedback(_id!);
      if (!mounted) return;
      setState(() {
        _replies = data;
      });
    }
  }

  void _loadStatuses() async {
    var data = await StatusRepository.getStatuses();
    if (!mounted) return;
    setState(() {
      _statuses = data;
    });
  }

  @override
  void initState() {
    super.initState();
    _loadStatuses();
    _loadFeedbacks();
  }

  Widget _loadTable() {
    if (_feedbacks.isNotEmpty) {
      return DataTable(
        columns: const [
          DataColumn(label: Text('Mã')),
          DataColumn(label: Text('Sinh viên gửi')),
          DataColumn(label: Text('Lớp')),
          DataColumn(label: Text('Chủ đề')),
          DataColumn(label: Text('Tiêu đề')),
          DataColumn(label: Text('Mức độ')),
          DataColumn(label: Text('Ngày gửi')),
          DataColumn(label: Text('Trạng thái')),
          DataColumn(label: Text('Thao tác')),
        ],
        rows: _feedbacks.map((FeedbackItem item) {
          String fullStudent =
              '${item.surname ?? ''} ${item.givenName ?? ''} (${item.studentCode ?? ''})'
                  .trim();
          return DataRow(
            cells: [
              DataCell(Text('#${item.id}')),
              DataCell(Text(fullStudent)),
              DataCell(Text(item.className ?? '')),
              DataCell(Text(item.subCategoryName ?? '')),
              DataCell(
                SizedBox(
                  width: 220,
                  child: Text(item.title, overflow: TextOverflow.ellipsis),
                ),
              ),
              DataCell(Text(item.priority)),
              DataCell(Text(Helper.formatDate(item.createdAt))),
              DataCell(Text(item.statusName ?? '')),
              DataCell(
                ElevatedButton.icon(
                  onPressed: () => _onDetails(item),
                  label: const Text('Xử lý'),
                  icon: const Icon(Icons.edit_note),
                ),
              ),
            ],
          );
        }).toList(),
      );
    } else {
      return const Padding(
        padding: EdgeInsets.all(16.0),
        child: Text('Không tìm thấy ý kiến nào phù hợp.'),
      );
    }
  }

  Widget _loadTableReplies() {
    if (_replies.isNotEmpty) {
      return DataTable(
        columns: const [
          DataColumn(label: Text('Người phản hồi')),
          DataColumn(label: Text('Nội dung')),
        ],
        rows: _replies.map((item) {
          return DataRow(
            cells: [
              DataCell(Text(item.authorDisplay)),
              DataCell(
                SizedBox(
                  width: 260,
                  child: Text(
                    item.replyContent,
                    overflow: TextOverflow.ellipsis,
                    maxLines: 2,
                  ),
                ),
              ),
            ],
          );
        }).toList(),
      );
    } else {
      return const Text('Chưa có lịch sử phản hồi.');
    }
  }

  void _onDetails(FeedbackItem item) async {
    setState(() {
      _id = item.id;
      _statusId = item.statusId;
      _error = null;
    });

    await _loadReplies();
    if (!mounted) return;

    final replyController = TextEditingController();

    var rs = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text('Xử lý ý kiến #${item.id}'),
          content: SingleChildScrollView(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    item.title,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Sinh viên: ${item.surname ?? ''} ${item.givenName ?? ''} - MSSV: ${item.studentCode ?? ''} (${item.className ?? ''})',
                  ),
                  Text('Ngày gửi: ${Helper.formatDate(item.createdAt)}'),
                  if (item.location != null && item.location!.isNotEmpty)
                    Text('Địa điểm / Học phần: ${item.location}'),
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    color: Colors.grey.shade100,
                    child: Text(item.content),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<int>(
                    initialValue: _statusId,
                    decoration: const InputDecoration(
                      labelText: 'Cập nhật trạng thái xử lý',
                      border: OutlineInputBorder(),
                    ),
                    items: _statuses.map((status) {
                      return DropdownMenuItem<int>(
                        value: status.id,
                        child: Text(status.name),
                      );
                    }).toList(),
                    onChanged: (value) {
                      _statusId = value;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: replyController,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText:
                          'Nội dung phản hồi chính thức từ Khoa CNTT (Tùy chọn)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (_error != null)
                    Text(_error!, style: const TextStyle(color: Colors.red)),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: _loadTableReplies(),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            ElevatedButton.icon(
              onPressed: () => Navigator.pop(dialogContext, false),
              label: const Text('Đóng'),
              icon: const Icon(Icons.cancel),
            ),
            ElevatedButton.icon(
              onPressed: () =>
                  _onSave(dialogContext, replyController.text.trim()),
              label: const Text('Lưu thay đổi'),
              icon: const Icon(Icons.save),
            ),
          ],
        );
      },
    );

    replyController.dispose();

    if (rs == true) {
      _loadFeedbacks();
    }
  }

  void _onSave(BuildContext dialogContext, String replyText) async {
    if (_id != null && _statusId != null) {
      int finalStatus = _statusId!;
      if (replyText.isNotEmpty && finalStatus == 1) {
        finalStatus = 4; // Đã phản hồi nếu Khoa nhập câu trả lời
      }

      int ret = await FeedbackRepository.updateStatus(_id!, finalStatus);

      String? adminId = await SessionHelper.memberId;
      if (replyText.isNotEmpty && adminId != null) {
        await FeedbackReplyRepository.add(
          FeedbackReply(
            feedbackId: _id!,
            memberId: adminId,
            replyContent: replyText,
          ),
        );
      }

      if (!mounted) return;
      if (ret > 0) {
        showMessage(context, 'Đã cập nhật trạng thái & phản hồi thành công');
        if (dialogContext.mounted) {
          Navigator.pop(dialogContext, true);
        }
        setState(() {
          _error = null;
        });
      } else {
        setState(() {
          _error = 'Cập nhật thất bại';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                FilterChip(
                  label: const Text('Tất cả'),
                  selected: _filterStatusId == null,
                  onSelected: (_) {
                    setState(() {
                      _filterStatusId = null;
                    });
                    _loadFeedbacks();
                  },
                ),
                ..._statuses.map((st) {
                  return FilterChip(
                    label: Text(st.name),
                    selected: _filterStatusId == st.id,
                    onSelected: (val) {
                      setState(() {
                        _filterStatusId = val ? st.id : null;
                      });
                      _loadFeedbacks();
                    },
                  );
                }),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.vertical,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: _loadTable(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:it_feedback_app/feedback_item.dart';
import 'package:it_feedback_app/feedback_reply.dart';
import 'package:it_feedback_app/feedback_reply_repository.dart';
import 'package:it_feedback_app/feedback_repository.dart';
import 'package:it_feedback_app/helper.dart';
import 'package:it_feedback_app/session_helper.dart';
import 'package:it_feedback_app/status.dart';
import 'package:it_feedback_app/status_repository.dart';

class DetailsPage extends StatefulWidget {
  final String title;
  const DetailsPage({super.key, required this.title});

  @override
  State<DetailsPage> createState() => _DetailsPageState();
}

class _DetailsPageState extends State<DetailsPage> {
  FeedbackItem? _feedback;
  List<FeedbackReply> _replies = [];
  List<FeedbackItem> _relation = [];
  List<Status> _statuses = [];
  String? _role;
  int? _selectedStatusId;
  final TextEditingController _replyController = TextEditingController();
  String? _error;
  bool _loaded = false;

  @override
  void dispose() {
    _replyController.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_loaded) {
      _loaded = true;
      int id = ModalRoute.of(context)!.settings.arguments as int;
      _loadFeedback(id);
    }
  }

  Future<void> _loadFeedback(int id) async {
    var role = await SessionHelper.role;
    var statuses = await StatusRepository.getStatuses();
    var obj = await FeedbackRepository.getFeedback(id);
    if (obj != null) {
      var replies = await FeedbackReplyRepository.getRepliesByFeedback(id);
      var relation = await FeedbackRepository.getFeedbacksRelation(obj);
      if (!mounted) return;
      setState(() {
        _role = role;
        _statuses = statuses;
        _feedback = obj;
        _selectedStatusId = obj.statusId;
        _replies = replies;
        _relation = relation;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: _feedback == null
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Image.asset(
                        'assets/categories/${_feedback!.categoryIcon ?? 'training.png'}',
                        width: 36,
                        height: 36,
                        errorBuilder: (context, error, stackTrace) =>
                            const Icon(Icons.forum, size: 32),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          _feedback!.title,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _loadTable(_feedback!),
                  const SizedBox(height: 20),
                  const Text(
                    'Nội dung chi tiết ý kiến:',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: Text(_feedback!.content),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Phản hồi từ Khoa CNTT & Trao đổi (${_replies.length}):',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (_replies.isEmpty)
                    const Text('Chưa có phản hồi nào cho ý kiến này.')
                  else
                    ..._replies.map((r) {
                      bool isOfficial =
                          r.roleName == 'admin' || r.roleName == 'lecturer';
                      return Card(
                        color: isOfficial ? Colors.blue.shade50 : Colors.white,
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          leading: Icon(
                            isOfficial ? Icons.verified_user : Icons.person,
                            color: isOfficial ? Colors.blue.shade800 : null,
                          ),
                          title: Text(
                            '${r.authorDisplay} • ${Helper.formatDate(r.replyDate)}',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 4.0),
                            child: Text(r.replyContent),
                          ),
                        ),
                      );
                    }),
                  const SizedBox(height: 12),
                  if (_role == 'admin' || _role == 'lecturer') ...[
                    Container(
                      padding: const EdgeInsets.all(12),
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: Colors.indigo.shade50,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.indigo.shade200),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: DropdownButtonFormField<int>(
                              initialValue: _selectedStatusId,
                              decoration: const InputDecoration(
                                labelText:
                                    'Khoa CNTT: Cập nhật trạng thái tiếp nhận',
                                border: OutlineInputBorder(),
                                isDense: true,
                              ),
                              items: _statuses.map((s) {
                                return DropdownMenuItem<int>(
                                  value: s.id,
                                  child: Text(s.name),
                                );
                              }).toList(),
                              onChanged: (val) {
                                setState(() {
                                  _selectedStatusId = val;
                                });
                              },
                            ),
                          ),
                          const SizedBox(width: 8),
                          ElevatedButton.icon(
                            onPressed: () =>
                                _onUpdateStatusOnly(_feedback!.id!),
                            icon: const Icon(Icons.fact_check),
                            label: const Text('Lưu trạng thái'),
                          ),
                        ],
                      ),
                    ),
                  ],
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _replyController,
                          decoration: InputDecoration(
                            labelText: (_role == 'admin' || _role == 'lecturer')
                                ? 'Nhập nội dung phản hồi chính thức từ Khoa CNTT'
                                : 'Nhập nội dung trao đổi / bổ sung ý kiến',
                            border: const OutlineInputBorder(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton.icon(
                        onPressed: () => _onAddReply(_feedback!.id!),
                        icon: const Icon(Icons.reply),
                        label: Text(
                          (_role == 'admin' || _role == 'lecturer')
                              ? 'Phản hồi'
                              : 'Gửi',
                        ),
                      ),
                    ],
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 8),
                    Text(_error!, style: const TextStyle(color: Colors.red)),
                  ],
                  if (_relation.isNotEmpty) ...[
                    const SizedBox(height: 28),
                    const Divider(),
                    const Text(
                      'Các ý kiến cùng chủ đề:',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _loadGridView(),
                  ],
                ],
              ),
            ),
    );
  }

  void _onUpdateStatusOnly(int feedbackId) async {
    if (_selectedStatusId == null) return;
    int ret = await FeedbackRepository.updateStatus(
      feedbackId,
      _selectedStatusId!,
    );
    if (!mounted) return;
    if (ret > 0) {
      showMessage(context, 'Đã cập nhật trạng thái tiếp nhận thành công');
      await _loadFeedback(feedbackId);
    }
  }

  void _onAddReply(int feedbackId) async {
    String? memberId = await SessionHelper.memberId;
    if (memberId == null) {
      if (!mounted) return;
      setState(() {
        _error = 'Vui lòng đăng nhập trước khi gửi phản hồi';
      });
      showMessage(context, 'Vui lòng đăng nhập trước');
      return;
    }

    String text = _replyController.text.trim();
    if (text.isEmpty) {
      setState(() {
        _error = 'Nội dung phản hồi không được để trống';
      });
      return;
    }

    try {
      int ret = await FeedbackReplyRepository.add(
        FeedbackReply(
          feedbackId: feedbackId,
          memberId: memberId,
          replyContent: text,
        ),
      );
      if ((_role == 'admin' || _role == 'lecturer') &&
          _feedback?.statusId == 1) {
        await FeedbackRepository.updateStatus(feedbackId, 4);
      }
      if (!mounted) return;
      if (ret > 0) {
        _replyController.clear();
        setState(() {
          _error = null;
        });
        showMessage(context, 'Đã gửi phản hồi thành công');
        await _loadFeedback(feedbackId);
      } else {
        setState(() {
          _error = 'Gửi phản hồi thất bại ($ret)';
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Lỗi khi gửi phản hồi: $e';
      });
    }
  }

  TableRow _tableRow(String label, String value) {
    return TableRow(
      children: [
        TableCell(
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ),
        TableCell(
          child: Padding(padding: const EdgeInsets.all(8.0), child: Text(value)),
        ),
      ],
    );
  }

  Widget _loadTable(FeedbackItem item) {
    return Table(
      border: TableBorder.all(color: Colors.grey.shade300),
      columnWidths: const {0: FixedColumnWidth(160), 1: FlexColumnWidth()},
      children: [
        _tableRow('Mã ý kiến', '#${item.id}'),
        _tableRow('Lĩnh vực', item.categoryName ?? ''),
        _tableRow('Chủ đề', item.subCategoryName ?? ''),
        _tableRow('Người gửi', item.senderDisplay),
        if (item.isAnonymous == 0 &&
            item.className != null &&
            item.className!.isNotEmpty)
          _tableRow('Lớp / Đơn vị', item.className!),
        if (item.location != null && item.location!.isNotEmpty)
          _tableRow('Phòng / Học phần', item.location!),
        _tableRow('Mức độ ưu tiên', item.priority),
        _tableRow('Trạng thái xử lý', item.statusName ?? ''),
        _tableRow('Thời gian gửi', Helper.formatDate(item.createdAt)),
      ],
    );
  }

  Widget _loadGridView() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _relation.length,
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 420,
        mainAxisExtent: 140,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
      ),
      itemBuilder: (context, index) {
        FeedbackItem item = _relation[index];
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(10.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  item.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Trạng thái: ${item.statusName ?? ''}'),
                    ElevatedButton.icon(
                      onPressed: () => _onDetails(item.id!),
                      label: const Text('Chi tiết'),
                      icon: const Icon(Icons.details, size: 16),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _onDetails(int id) async {
    await Navigator.popAndPushNamed(context, '/details', arguments: id);
  }
}

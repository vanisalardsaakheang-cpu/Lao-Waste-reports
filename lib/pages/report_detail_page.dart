import 'dart:convert';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../widgets/common.dart';

class ReportDetailPage extends StatefulWidget {
  final String reportId;
  final Map<String, dynamic> initialData;

  const ReportDetailPage({
    super.key,
    required this.reportId,
    required this.initialData,
  });

  @override
  State<ReportDetailPage> createState() => _ReportDetailPageState();
}

class _ReportDetailPageState extends State<ReportDetailPage> {
  final _comment = TextEditingController();
  Uint8List? _commentImage;
  bool _sendingComment = false;
  bool _uploadingCompletion = false;

  DocumentReference<Map<String, dynamic>> get _reportRef =>
      FirebaseFirestore.instance.collection('reports').doc(widget.reportId);

  void _message(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _pickCommentImage(ImageSource source) async {
    final file = await ImagePicker().pickImage(
      source: source,
      imageQuality: 35,
      maxWidth: 700,
    );
    if (file == null) return;
    final bytes = await file.readAsBytes();
    if (mounted) setState(() => _commentImage = bytes);
  }

  Future<void> _addComment() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      _message('ກະລຸນາເຂົ້າສູ່ລະບົບກ່ອນເພື່ອຄອມເມັນ');
      return;
    }
    if (_comment.text.trim().isEmpty && _commentImage == null) {
      _message('ກະລຸນາພິມຄອມເມັນ ຫຼືເພີ່ມຮູບ');
      return;
    }

    setState(() => _sendingComment = true);
    try {
      final profile = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();
      final data = profile.data() ?? <String, dynamic>{};
      await _reportRef.collection('comments').add({
        'uid': user.uid,
        'userName': [data['firstName'], data['lastName']]
            .whereType<String>()
            .where((v) => v.trim().isNotEmpty)
            .join(' '),
        'email': user.email ?? '',
        'text': _comment.text.trim(),
        'imageBase64': _commentImage == null ? null : base64Encode(_commentImage!),
        'createdAt': FieldValue.serverTimestamp(),
      });
      _comment.clear();
      setState(() => _commentImage = null);
      _message('ເພີ່ມຄອມເມັນແລ້ວ');
    } catch (error) {
      _message('ເພີ່ມຄອມເມັນບໍ່ສຳເລັດ: $error');
    } finally {
      if (mounted) setState(() => _sendingComment = false);
    }
  }

  Future<void> _addCompletionPhoto() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      _message('ກະລຸນາ Login ກ່ອນເພີ່ມຮູບການອະນາໄມ');
      return;
    }
    final file = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 40,
      maxWidth: 800,
    );
    if (file == null) return;

    setState(() => _uploadingCompletion = true);
    try {
      final bytes = await file.readAsBytes();
      await _reportRef.update({
        'completionImageBase64': base64Encode(bytes),
        'completionNote': 'ດຳເນີນການອະນາໄມສຳເລັດແລ້ວ',
        'completedAt': FieldValue.serverTimestamp(),
        'status': kStatuses.last,
      });
      _message('ເພີ່ມຮູບຫຼັງອະນາໄມແລະປ່ຽນສະຖານະແລ້ວ');
    } catch (error) {
      _message('ບັນທຶກຮູບບໍ່ສຳເລັດ: $error');
    } finally {
      if (mounted) setState(() => _uploadingCompletion = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: kGreen,
        foregroundColor: Colors.white,
        title: const Text('ລາຍລະອຽດໂພດ'),
      ),
      body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: _reportRef.snapshots(),
        builder: (context, reportSnap) {
          final data = reportSnap.data?.data() ?? widget.initialData;
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              _ReportContent(data: data),
              const SizedBox(height: 20),
              _CompletionSection(
                data: data,
                busy: _uploadingCompletion,
                onAddPhoto: _addCompletionPhoto,
              ),
              const SizedBox(height: 24),
              const SectionTitle(Icons.forum_outlined, 'ຄອມເມັນ'),
              _CommentComposer(
                controller: _comment,
                image: _commentImage,
                busy: _sendingComment,
                onPick: _pickCommentImage,
                onSend: _addComment,
              ),
              const SizedBox(height: 12),
              StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                stream: _reportRef.collection('comments').snapshots(),
                builder: (context, commentsSnap) {
                  if (commentsSnap.hasError) {
                    return const Text('ອ່ານຄອມເມັນບໍ່ສຳເລັດ');
                  }
                  final comments = [...commentsSnap.data?.docs ?? []];
                  comments.sort((a, b) => _time(b.data()['createdAt'])
                      .compareTo(_time(a.data()['createdAt'])));
                  if (comments.isEmpty) return const Text('ຍັງບໍ່ມີຄອມເມັນ');
                  return Column(
                    children: comments
                        .map((doc) => _CommentCard(data: doc.data()))
                        .toList(),
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }

  static DateTime _time(dynamic value) => value is Timestamp
      ? value.toDate()
      : DateTime.fromMillisecondsSinceEpoch(0);

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }
}

class _ReportContent extends StatelessWidget {
  final Map<String, dynamic> data;
  const _ReportContent({required this.data});

  @override
  Widget build(BuildContext context) {
    final image = data['imageBase64'] as String?;
    final status = kStatuses.indexOf(data['status'] ?? kStatuses.first);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      if (image != null)
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Image.memory(base64Decode(image), height: 260, width: double.infinity, fit: BoxFit.cover),
        ),
      const SizedBox(height: 16),
      Text(data['type'] ?? '', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: kGreen)),
      const SizedBox(height: 10),
      Row(children: [
        const Icon(Icons.place, color: kGreen2),
        const SizedBox(width: 8),
        Expanded(child: Text(data['place'] ?? '')),
      ]),
      const SizedBox(height: 12),
      Text(data['description'] ?? '', style: const TextStyle(fontSize: 16, height: 1.7)),
      const SizedBox(height: 18),
      StatusStepper(status < 0 ? 0 : status),
    ]);
  }
}

class _CompletionSection extends StatelessWidget {
  final Map<String, dynamic> data;
  final bool busy;
  final VoidCallback onAddPhoto;
  const _CompletionSection({required this.data, required this.busy, required this.onAddPhoto});

  @override
  Widget build(BuildContext context) {
    final image = data['completionImageBase64'] as String?;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: kLight, borderRadius: BorderRadius.circular(16), border: Border.all(color: kBorder)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('ຫຼັກຖານຫຼັງອະນາໄມ', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: kGreen)),
        const SizedBox(height: 10),
        if (image != null)
          ClipRRect(borderRadius: BorderRadius.circular(12), child: Image.memory(base64Decode(image), height: 220, width: double.infinity, fit: BoxFit.cover))
        else
          const Text('ຍັງບໍ່ມີຮູບຢືນຢັນການອະນາໄມ'),
        const SizedBox(height: 12),
        FilledButton.icon(
          onPressed: busy ? null : onAddPhoto,
          icon: busy ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Icon(Icons.add_a_photo),
          label: Text(image == null ? 'ເພີ່ມຮູບຫຼັງອະນາໄມ' : 'ປ່ຽນຮູບຫຼັງອະນາໄມ'),
        ),
      ]),
    );
  }
}

class _CommentComposer extends StatelessWidget {
  final TextEditingController controller;
  final Uint8List? image;
  final bool busy;
  final Future<void> Function(ImageSource) onPick;
  final VoidCallback onSend;
  const _CommentComposer({required this.controller, required this.image, required this.busy, required this.onPick, required this.onSend});

  @override
  Widget build(BuildContext context) => Column(children: [
        TextField(controller: controller, maxLines: 3, decoration: const InputDecoration(border: OutlineInputBorder(), hintText: 'ຂຽນຄອມເມັນ...')),
        if (image != null) Padding(padding: const EdgeInsets.only(top: 8), child: Image.memory(image!, height: 120, fit: BoxFit.cover)),
        Row(children: [
          TextButton.icon(onPressed: () => onPick(ImageSource.camera), icon: const Icon(Icons.camera_alt), label: const Text('ຖ່າຍຮູບ')),
          TextButton.icon(onPressed: () => onPick(ImageSource.gallery), icon: const Icon(Icons.image), label: const Text('ເລືອກຮູບ')),
          const Spacer(),
          FilledButton.icon(onPressed: busy ? null : onSend, icon: const Icon(Icons.send), label: const Text('ສົ່ງ')),
        ]),
      ]);
}

class _CommentCard extends StatelessWidget {
  final Map<String, dynamic> data;
  const _CommentCard({required this.data});

  @override
  Widget build(BuildContext context) {
    final image = data['imageBase64'] as String?;
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text((data['userName'] as String?)?.isNotEmpty == true ? data['userName'] : (data['email'] ?? 'ຜູ້ໃຊ້'), style: const TextStyle(fontWeight: FontWeight.bold, color: kGreen)),
          if ((data['text'] as String?)?.isNotEmpty == true) ...[
            const SizedBox(height: 6),
            Text(data['text']),
          ],
          if (image != null) ...[
            const SizedBox(height: 8),
            ClipRRect(borderRadius: BorderRadius.circular(8), child: Image.memory(base64Decode(image), height: 150, fit: BoxFit.cover)),
          ],
        ]),
      ),
    );
  }
}

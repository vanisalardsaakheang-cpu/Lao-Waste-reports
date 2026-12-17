import 'dart:convert';
import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import '../widgets/common.dart';

class AddReportPage extends StatelessWidget {
  const AddReportPage({super.key});

  @override
  Widget build(BuildContext context) =>
      LoginRequired(builder: (user) => _AddForm(user: user));
}

class _AddForm extends StatefulWidget {
  final User user;
  const _AddForm({required this.user});

  @override
  State<_AddForm> createState() => _AddFormState();
}

class _AddFormState extends State<_AddForm> {
  final _form = GlobalKey<FormState>();
  final _place = TextEditingController();
  final _desc = TextEditingController();
  String _type = kTypes.first;
  Uint8List? _image;
  Position? _pos;
  bool _busy = false;

  void _msg(String t) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t)));

  Future<void> _pick(ImageSource s) async {
    // ຍໍ່ຮູບໃຫ້ນ້ອຍ ເພື່ອເກັບໃນ Firestore ໄດ້ (ຈຳກັດ ~1MB ຕໍ່ເອກະສານ)
    final x = await ImagePicker()
        .pickImage(source: s, imageQuality: 40, maxWidth: 800);
    if (x == null) return;
    final bytes = await x.readAsBytes();
    setState(() => _image = bytes);
  }

  Future<void> _locate() async {
    try {
      var p = await Geolocator.checkPermission();
      if (p == LocationPermission.denied) p = await Geolocator.requestPermission();
      if (p == LocationPermission.denied || p == LocationPermission.deniedForever) {
        return _msg('ບໍ່ໄດ້ຮັບອະນຸຍາດໃຊ້ຕຳແໜ່ງ');
      }
      final pos = await Geolocator.getCurrentPosition();
      setState(() => _pos = pos);
    } catch (e) {
      _msg('ດຶງຕຳແໜ່ງບໍ່ໄດ້: $e');
    }
  }

  Future<void> _submit() async {
    // ກວດ login ຊ້ຳກ່ອນບັນທຶກ
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return _msg('ກະລຸນາເຂົ້າສູ່ລະບົບກ່ອນ');
    if (!_form.currentState!.validate()) return;
    if (_image == null) return _msg('ກະລຸນາເພີ່ມຮູບພາບ');

    setState(() => _busy = true);
    try {
      final db = FirebaseFirestore.instance;
      final profile = await db.collection('users').doc(user.uid).get();
      await db.collection('reports').add({
        'uid': user.uid,
        'userName': profile.data()?['firstName'] ?? '',
        'type': _type,
        'place': _place.text.trim(),
        'description': _desc.text.trim(),
        'lat': _pos?.latitude,
        'lng': _pos?.longitude,
        'imageBase64': base64Encode(_image!),
        'status': kStatuses.first,
        'createdAt': FieldValue.serverTimestamp(),
      });
      _place.clear();
      _desc.clear();
      setState(() {
        _image = null;
        _pos = null;
      });
      if (!mounted) return;
      _msg('ສົ່ງຄຳແຈ້ງສຳເລັດ!');
      DefaultTabController.of(context).animateTo(2); // ໄປເບິ່ງສະຖານະ
    } catch (e) {
      _msg('ເກີດຂໍ້ຜິດພາດ: $e');
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  void dispose() {
    _place.dispose();
    _desc.dispose();
    super.dispose();
  }

  InputDecoration _deco(String label, IconData icon) => InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: kGreen),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      );

  String? _req(String? v) =>
      (v == null || v.trim().isEmpty) ? 'ກະລຸນາຕື່ມຂໍ້ມູນ' : null;

  @override
  Widget build(BuildContext context) => Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: ListView(padding: const EdgeInsets.all(24), children: [
            const SectionTitle(Icons.add_a_photo, 'ແຈ້ງບ່ອນທີ່ມີຂີ້ເຫຍື້ອ'),
            Form(
              key: _form,
              child: Column(children: [
                // ຮູບພາບ
                GestureDetector(
                  onTap: () => _pick(ImageSource.gallery),
                  child: Container(
                    height: 220,
                    width: double.infinity,
                    clipBehavior: Clip.antiAlias,
                    decoration: BoxDecoration(
                        color: const Color(0xFFCFE3D3),
                        borderRadius: BorderRadius.circular(12)),
                    child: _image == null
                        ? const Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.add_a_photo, size: 44, color: kGreen),
                              SizedBox(height: 8),
                              Text('ກົດເພື່ອເພີ່ມຮູບພາບ',
                                  style: TextStyle(color: kGreen)),
                            ])
                        : Image.memory(_image!, fit: BoxFit.cover),
                  ),
                ),
                Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  TextButton.icon(
                      onPressed: () => _pick(ImageSource.camera),
                      icon: const Icon(Icons.camera_alt),
                      label: const Text('ຖ່າຍຮູບ')),
                  TextButton.icon(
                      onPressed: () => _pick(ImageSource.gallery),
                      icon: const Icon(Icons.photo_library),
                      label: const Text('ເລືອກຮູບ')),
                ]),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  initialValue: _type,
                  decoration: _deco('ປະເພດຂີ້ເຫຍື້ອ', Icons.category),
                  items: kTypes
                      .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                      .toList(),
                  onChanged: (v) => setState(() => _type = v!),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _place,
                  decoration: _deco('ສະຖານທີ່ (ບ້ານ, ເມືອງ, ຖະໜົນ)', Icons.place),
                  validator: _req,
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerLeft,
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                        foregroundColor: kGreen, side: const BorderSide(color: kGreen, width: 2)),
                    onPressed: _locate,
                    icon: const Icon(Icons.my_location),
                    label: Text(_pos == null
                        ? 'ໃຊ້ຕຳແໜ່ງປັດຈຸບັນ (GPS)'
                        : 'ບັນທຶກແລ້ວ: ${_pos!.latitude.toStringAsFixed(5)}, ${_pos!.longitude.toStringAsFixed(5)}'),
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _desc,
                  maxLines: 4,
                  decoration: _deco('ລາຍງານ / ລາຍລະອຽດ', Icons.edit_note),
                  validator: _req,
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(backgroundColor: kGreen),
                    onPressed: _busy ? null : _submit,
                    icon: _busy
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                        : const Icon(Icons.check),
                    label: const Text('ໂພດແຈ້ງຂີ້ເຫຍື້ອ', style: TextStyle(fontSize: 16)),
                  ),
                ),
                const SizedBox(height: 24),
                const Align(
                    alignment: Alignment.centerLeft,
                    child: Text('ສະຖານະຫຼັງໂພດ',
                        style: TextStyle(fontWeight: FontWeight.w800, color: kGreen))),
                const SizedBox(height: 10),
                const StatusStepper(0),
              ]),
            ),
          ]),
        ),
      );
}

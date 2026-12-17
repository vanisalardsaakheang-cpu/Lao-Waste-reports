import 'dart:convert';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../pages/login_page.dart';

const kGreen = Color(0xFF1B5E3B);
const kGreen2 = Color(0xFF2E7D32);
const kLight = Color(0xFFF1F8F2);
const kBorder = Color(0xFFCFE0D4);

const kTypes = [
  'ຂີ້ເຫຍື້ອຖິ້ມຊະຊາຍ',
  'ຂີ້ເຫຍື້ອຂ້າງທາງ',
  'ຂີ້ເຫຍື້ອລົ້ນຖັງ',
  'ຂີ້ເຫຍື້ອໃນຄອງ/ນ້ຳ',
  'ອື່ນໆ',
];
const kStatuses = [
  'ສົ່ງຄຳແຈ້ງແລ້ວ',
  'ຮັບຄຳແຈ້ງແລ້ວ ລໍຖ້າກວດ',
  'ກຳລັງດຳເນີນການ',
  'ສຳເລັດແລ້ວ',
];

class LogoBadge extends StatelessWidget {
  final double size;
  final bool dark; // true = ພື້ນຂຽວ ຕົວໜັງສືຂາວ
  const LogoBadge({super.key, this.size = 48, this.dark = false});

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
            color: dark ? kGreen : Colors.white, shape: BoxShape.circle),
        child: Text('LWRP',
            style: TextStyle(
                color: dark ? Colors.white : kGreen,
                fontWeight: FontWeight.w800,
                fontSize: size * 0.27)),
      );
}

class SectionTitle extends StatelessWidget {
  final IconData icon;
  final String text;
  const SectionTitle(this.icon, this.text, {super.key});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Row(children: [
          Icon(icon, color: kGreen),
          const SizedBox(width: 10),
          Text(text,
              style: const TextStyle(
                  fontSize: 20, fontWeight: FontWeight.w800, color: kGreen)),
        ]),
      );
}

/// ແຖບສະຖານະ 4 ຂັ້ນ
class StatusStepper extends StatelessWidget {
  final int current;
  const StatusStepper(this.current, {super.key});

  @override
  Widget build(BuildContext context) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: List.generate(kStatuses.length, (i) {
          final on = i <= current;
          return Expanded(
            child: Padding(
              padding: EdgeInsets.only(right: i == 3 ? 0 : 6),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Container(
                    height: 6,
                    decoration: BoxDecoration(
                        color: on ? kGreen2 : const Color(0xFFD7E3DA),
                        borderRadius: BorderRadius.circular(3))),
                const SizedBox(height: 6),
                Text(kStatuses[i],
                    style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: on ? kGreen : const Color(0xFF5A6E62))),
              ]),
            ),
          );
        }),
      );
}

class ReportCard extends StatelessWidget {
  final Map<String, dynamic> data;
  final bool showStepper;
  final VoidCallback? onTap;
  const ReportCard(
    this.data, {
    super.key,
    this.showStepper = true,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final status = kStatuses.indexOf(data['status'] ?? kStatuses.first);
    final img = data['imageBase64'] as String?;
    final imageUrl = data['imageUrl'] as String?;
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
          border: Border.all(color: kBorder),
          borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: onTap,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          if (img != null)
            Image.memory(base64Decode(img),
                height: 200, width: double.infinity, fit: BoxFit.cover),
          if (img == null && imageUrl != null)
            Image.network(imageUrl,
                height: 200, width: double.infinity, fit: BoxFit.cover),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    const Icon(Icons.delete_outline,
                        size: 18, color: kGreen),
                    const SizedBox(width: 6),
                    Text(data['type'] ?? '',
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                  ]),
                  const SizedBox(height: 6),
                  Row(children: [
                    const Icon(Icons.place, size: 18, color: kGreen2),
                    const SizedBox(width: 6),
                    Expanded(child: Text(data['place'] ?? '')),
                  ]),
                  const SizedBox(height: 6),
                  Text(data['description'] ?? '',
                      style: const TextStyle(height: 1.6)),
                  if (showStepper) ...[
                    const SizedBox(height: 14),
                    StatusStepper(status < 0 ? 0 : status),
                  ],
                ]),
          ),
        ]),
      ),
    );
  }
}

/// ຫໍ່ໜ້າທີ່ຕ້ອງ login: ຖ້າຍັງບໍ່ login ຈະສະແດງແຈ້ງເຕືອນ + ປຸ່ມໄປໜ້າ Login
class LoginRequired extends StatelessWidget {
  final Widget Function(User user) builder;
  const LoginRequired({super.key, required this.builder});

  @override
  Widget build(BuildContext context) => StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final user = snap.data;
          if (user != null) return builder(user);
          return Center(
            child: Container(
              margin: const EdgeInsets.all(24),
              padding: const EdgeInsets.all(24),
              constraints: const BoxConstraints(maxWidth: 380),
              decoration: BoxDecoration(
                  color: kLight,
                  border: Border.all(color: kGreen2, width: 2),
                  borderRadius: BorderRadius.circular(16)),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                const Icon(Icons.lock_outline, size: 44, color: kGreen),
                const SizedBox(height: 8),
                const Text('ກະລຸນາເຂົ້າສູ່ລະບົບກ່ອນ',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                const SizedBox(height: 6),
                const Text('ຕ້ອງ login ກ່ອນຈຶ່ງຈະໂພດຮູບ ແລະ ເບິ່ງຄຳແຈ້ງຂອງທ່ານໄດ້',
                    textAlign: TextAlign.center),
                const SizedBox(height: 16),
                FilledButton(
                  style: FilledButton.styleFrom(
                      backgroundColor: kGreen, minimumSize: const Size(double.infinity, 46)),
                  onPressed: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const LoginPage())),
                  child: const Text('ເຂົ້າສູ່ລະບົບ'),
                ),
              ]),
            ),
          );
        },
      );
}

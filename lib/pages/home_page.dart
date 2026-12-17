import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../widgets/common.dart';
import 'account_page.dart';
import 'add_report_page.dart';
import 'login_page.dart';
import 'report_detail_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: kGreen,
          foregroundColor: Colors.white,
          titleSpacing: 16,
          title: const Row(children: [
            LogoBadge(size: 40),
            SizedBox(width: 10),
            Flexible(
              child: Text('Lao Waste Reports',
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
            ),
          ]),
          actions: [
            StreamBuilder<User?>(
              stream: FirebaseAuth.instance.authStateChanges(),
              builder: (context, snap) => snap.data == null
                  ? TextButton.icon(
                      style: TextButton.styleFrom(foregroundColor: Colors.white),
                      icon: const Icon(Icons.person_outline),
                      label: const Text('ເຂົ້າສູ່ລະບົບ'),
                      onPressed: () => Navigator.push(context,
                          MaterialPageRoute(builder: (_) => const LoginPage())),
                    )
                  : TextButton.icon(
                      style: TextButton.styleFrom(foregroundColor: Colors.white),
                      icon: const Icon(Icons.logout),
                      label: const Text('ອອກ'),
                      onPressed: () => FirebaseAuth.instance.signOut(),
                    ),
            ),
            const SizedBox(width: 8),
          ],
          bottom: const TabBar(
            indicatorSize: TabBarIndicatorSize.tab,
            dividerColor: Colors.transparent,
            labelColor: kGreen,
            unselectedLabelColor: Colors.white,
            indicator: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.all(Radius.circular(999))),
            tabs: [
              Tab(icon: Icon(Icons.home), text: 'ໜ້າຫຼັກ'),
              Tab(icon: Icon(Icons.add_a_photo), text: 'ແຈ້ງຂີ້ເຫຍື້ອ'),
              Tab(icon: Icon(Icons.account_circle), text: 'ບັນຊີຂອງຂ້ອຍ'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [_HomeTab(), AddReportPage(), AccountPage()],
        ),
      ),
    );
  }
}
class _HomeTab extends StatelessWidget {
  const _HomeTab();

  @override
  Widget build(BuildContext context) {
    return ListView(children: [
      // ---- Banner
      Container(
        color: kLight,
        padding: const EdgeInsets.all(24),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('ຮ່ວມກັນເຮັດໃຫ້ລາວສະອາດ',
              style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: kGreen)),
          const SizedBox(height: 8),
          const Text(
              'ພົບຂີ້ເຫຍື້ອຖິ້ມຊະຊາຍ ຫຼື ຂີ້ເຫຍື້ອຂ້າງທາງ ຖ່າຍຮູບ ແລະ ແຈ້ງສະຖານທີ່ ເພື່ອໃຫ້ໜ່ວຍງານທີ່ກ່ຽວຂ້ອງເຂົ້າມາດູແລ',
              style: TextStyle(height: 1.7)),
          const SizedBox(height: 16),
          FilledButton.icon(
            style: FilledButton.styleFrom(
                backgroundColor: kGreen, minimumSize: const Size(200, 46)),
            icon: const Icon(Icons.add_a_photo),
            label: const Text('ແຈ້ງຂີ້ເຫຍື້ອ'),
            onPressed: () => DefaultTabController.of(context).animateTo(1),
          ),
        ]),
      ),
      // ---- ກິດຈະກຳ ແລະ ໂຄງການ
      Padding(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: const [
          SectionTitle(Icons.campaign, 'ກິດຈະກຳ ແລະ ໂຄງການ'),
          Wrap(spacing: 16, runSpacing: 16, children: [
            _ActCard(Icons.groups, 'ໂຄງການອາສາສະໝັກເກັບຂີ້ເຫຍື້ອ'),
            _ActCard(Icons.autorenew, 'ໂຄງການປ່ຽນພາດສະຕິກໃຫ້ເປັນເຄື່ອງໃຊ້'),
            _ActCard(Icons.recycling, 'ໂຄງການຣີໄຊເຄິນອື່ນໆ'),
          ]),
        ]),
      ),
      // ---- ໂພດທັງໝົດຈາກ Firestore
      StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('reports').snapshots(),
        builder: (context, snap) {
          if (snap.hasError) {
            return const Padding(
              padding: EdgeInsets.all(24),
              child: Text('ເຊື່ອມຕໍ່ Firestore ບໍ່ສຳເລັດ'),
            );
          }
          if (snap.connectionState == ConnectionState.waiting) {
            return const Padding(
              padding: EdgeInsets.all(32),
              child: Center(child: CircularProgressIndicator()),
            );
          }
          final docs = snap.data?.docs ?? [];
          return Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const SectionTitle(Icons.eco, 'ໂພດຮັກສາສິ່ງແວດລ້ອມ'),
              if (docs.isEmpty)
                const Text('ຍັງບໍ່ມີໃຜໂພດລາຍງານ')
              else
                ...docs.map((d) {
  final data = d.data() as Map<String, dynamic>;
  return GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTap: () => Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ReportDetailPage(
          reportId: d.id,
          initialData: data,
        ),
      ),
    ),
    child: ReportCard(data),
  );
}),
            ]),
          );
        },
      ),
    ]);
  }
}
class _ActCard extends StatelessWidget {
  final IconData icon;
  final String title;
  const _ActCard(this.icon, this.title);

  @override
  Widget build(BuildContext context) => Container(
        width: 260,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
            border: Border.all(color: kBorder), borderRadius: BorderRadius.circular(16)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          CircleAvatar(
              radius: 24,
              backgroundColor: const Color(0xFFE8F5E9),
              child: Icon(icon, color: kGreen)),
          const SizedBox(height: 12),
          Text(title,
              style: const TextStyle(fontWeight: FontWeight.bold, height: 1.6)),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
                color: kGreen, borderRadius: BorderRadius.circular(999)),
            child: const Text('ໃນໄວໆນີ້',
                style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
          ),
        ]),
      );
}


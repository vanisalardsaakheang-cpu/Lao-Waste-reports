import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../widgets/common.dart';
import 'report_detail_page.dart';

class AccountPage extends StatelessWidget {
  const AccountPage({super.key});

  @override
  Widget build(BuildContext context) => LoginRequired(
        builder: (user) => StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
          stream: FirebaseFirestore.instance
              .collection('users')
              .doc(user.uid)
              .snapshots(),
          builder: (context, profileSnapshot) {
            final profile = profileSnapshot.data?.data() ?? {};
            return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: FirebaseFirestore.instance
                  .collection('reports')
                  .where('uid', isEqualTo: user.uid)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return _FirestoreError(error: snapshot.error);
                }
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                final reports = snapshot.data?.docs ?? [];
                return ListView(
                  padding: const EdgeInsets.all(24),
                  children: [
                    const SectionTitle(
                        Icons.account_circle, 'ບັນຊີຂອງຂ້ອຍ'),
                    if ((profile['firstName'] ?? '').toString().isNotEmpty)
                      Text(
                        '${profile['firstName']} ${profile['lastName'] ?? ''}',
                        style: const TextStyle(
                            fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                    Text(user.email ?? '',
                        style: const TextStyle(color: kGreen)),
                    if ((profile['phone'] ?? '').toString().isNotEmpty)
                      Text('ເບີໂທ: ${profile['phone']}'),
                    const SizedBox(height: 20),
                    Text('ຄຳແຈ້ງຂອງຂ້ອຍ (${reports.length})',
                        style: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 12),
                    if (reports.isEmpty)
                      const Text('ຍັງບໍ່ມີຄຳແຈ້ງ')
                    else
                      ...reports.map((doc) => ReportCard(
                            doc.data(),
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => ReportDetailPage(
                                  reportId: doc.id,
                                  initialData: doc.data(),
                                ),
                              ),
                            ),
                          )),
                  ],
                );
              },
            );
          },
        ),
      );
}

class _FirestoreError extends StatelessWidget {
  final Object? error;
  const _FirestoreError({this.error});

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text('ເຊື່ອມຕໍ່ Firestore ບໍ່ສຳເລັດ\n$error',
              textAlign: TextAlign.center),
        ),
      );
}

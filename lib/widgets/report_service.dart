
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';

class ReportService {
  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  final FirebaseStorage _storage =
      FirebaseStorage.instance;

  final FirebaseAuth _auth =
      FirebaseAuth.instance;

  Future<String> addReport({
    required String title,
    required String description,
    required String location,
    required XFile image,
  }) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('Please login first');
    }

    // Upload image to Firebase Storage
    final imageBytes = await image.readAsBytes();

    final imageRef = _storage.ref().child(
      'reports/${user.uid}/${DateTime.now().millisecondsSinceEpoch}_${image.name}',
    );

    await imageRef.putData(
      imageBytes,
      SettableMetadata(
        contentType: image.mimeType ?? 'image/jpeg',
      ),
    );

    final imageUrl = await imageRef.getDownloadURL();

    // Save report to Firestore
    final docRef = await _firestore
        .collection('reports')
        .add({
      'uid': user.uid,
      'type': title,
      'description': description,
      'place': location,
      'imageUrl': imageUrl,
      'status': 'ສົ່ງຄຳແຈ້ງແລ້ວ',
      'createdAt': FieldValue.serverTimestamp(),
    });

    return docRef.id;
  }
}

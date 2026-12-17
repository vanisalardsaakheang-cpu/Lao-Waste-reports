import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

/// Performs a real server read after Firebase has initialized.
/// This verifies that Firestore is reachable and that its rules allow reads.
class FirebaseConnection {
  static Future<bool> check() async {
    try {
      await FirebaseFirestore.instance
          .collection('reports')
          .limit(1)
          .get(const GetOptions(source: Source.server));
      debugPrint('Firebase connection: OK (Firestore server reachable)');
      return true;
    } on FirebaseException catch (error) {
      debugPrint(
        'Firebase connection failed: ${error.code} ${error.message ?? ''}',
      );
      return false;
    } catch (error) {
      debugPrint('Firebase connection failed: $error');
      return false;
    }
  }
}

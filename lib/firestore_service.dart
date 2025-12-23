import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'movie_model.dart';

class FirestoreService {
  final CollectionReference _movieCollection = FirebaseFirestore.instance
      .collection('movies');

  final String uid = FirebaseAuth.instance.currentUser!.uid;

  // Stream only movies belonging to the current user
  Stream<List<Movie>> getMovies() {
    return _movieCollection
        .where('userId', isEqualTo: uid) // Filter by User ID
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            return Movie.fromFirestore(
              doc.data() as Map<String, dynamic>,
              doc.id,
            );
          }).toList();
        });
  }

  Future<void> addMovie(String title, String genre, String? imageUrl) {
    return _movieCollection.add({
      'title': title,
      'genre': genre,
      'imageUrl': imageUrl,
      'userId': uid, // Save the User ID with the movie
    });
  }

  Future<void> deleteMovie(String id) => _movieCollection.doc(id).delete();
}

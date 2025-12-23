class Movie {
  final String id;
  final String title;
  final String genre;
  final String? imageUrl;

  Movie({
    required this.id,
    required this.title,
    required this.genre,
    this.imageUrl,
  });

  // Creates a Movie object from a Firebase document
  factory Movie.fromFirestore(Map<String, dynamic> data, String id) {
    return Movie(
      id: id,
      title: data['title'] ?? 'Untitled',
      genre: data['genre'] ?? 'Unknown',
      imageUrl: data['imageUrl'],
    );
  }

  // Converts Movie object to a Map for Firebase storage
  Map<String, dynamic> toMap() {
    return {'title': title, 'genre': genre, 'imageUrl': imageUrl};
  }
}

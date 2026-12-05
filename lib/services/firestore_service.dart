import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/cloth.dart';
import '../models/user_model.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// Retourne l'utilisateur si login + password sont corrects, sinon null.
  Future<UserModel?> login(String login, String password) async {
    final doc = await _db.collection('users').doc(login).get();
    if (!doc.exists) return null;

    final user = UserModel.fromMap(doc.id, doc.data()!);
    if (user.password != password) return null;
    return user;
  }

  Stream<List<Cloth>> getClothes() {
    return _db.collection('clothes').snapshots().map((snapshot) =>
        snapshot.docs.map((d) => Cloth.fromMap(d.id, d.data())).toList());
  }

  Future<void> addCloth(Cloth cloth) async {
    await _db.collection('clothes').add(cloth.toMap());
  }

  /// Ajoute au panier, avec la taille, la couleur et l'image choisies.
  Future<void> addToCart(
    String login,
    Cloth cloth, {
    String? color,
    String? imageUrl,
    String? size,
  }) async {
    await _db.collection('cart').add({
      'userId': login,
      'clothId': cloth.id,
      'title': color == null ? cloth.title : '${cloth.title} · $color',
      'size': size ?? cloth.size,
      'price': cloth.price,
      'imageUrl': imageUrl ?? cloth.imageUrl,
    });
  }

  Stream<List<Map<String, dynamic>>> getCart(String login) {
    return _db
        .collection('cart')
        .where('userId', isEqualTo: login)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((d) => {'id': d.id, ...d.data()})
            .toList());
  }

  Future<void> removeFromCart(String cartItemId) async {
    await _db.collection('cart').doc(cartItemId).delete();
  }

  Future<UserModel?> getUser(String login) async {
    final doc = await _db.collection('users').doc(login).get();
    if (!doc.exists) return null;
    return UserModel.fromMap(doc.id, doc.data()!);
  }

  Future<void> updateUser(UserModel user) async {
    await _db.collection('users').doc(user.login).update(user.toMap());
  }
}
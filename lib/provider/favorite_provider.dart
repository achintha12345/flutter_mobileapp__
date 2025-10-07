import 'package:ezy_mart/models/favorite_models.dart';
import 'package:flutter_riverpod/legacy.dart';

final favoriteProvider =
    StateNotifierProvider<FavoriteNotifier, Map<String, FavoriteModel>>((ref) {
      return FavoriteNotifier();
    });

class FavoriteNotifier extends StateNotifier<Map<String, FavoriteModel>> {
  FavoriteNotifier() : super({});

  //ia to add product to favorite
  void addProductToFavorite({
    required String productName,
    required int productprice,
    required List imageUrl,
    required String productId,
  }) {
    state[productId] = FavoriteModel(
      productId: productId,
      productName: productName,
      productprice: productprice,
      imageUrl: imageUrl,
    );
    //notify listeners that the state has changed
    state = {...state};
  }

  //remove all item from favorite
  void removeAllItem() {
    state.clear();

    //notify listeners that the state has changed
    state = {...state};
  }

  //remove favorite item
  void removeItem(String productId) {
    state.remove(productId);

    //notify listeners that the state has changed
    state = {...state};
  }

  //retrive value from tha state object
  Map<String, FavoriteModel> get getFavoriteItems => state;

}

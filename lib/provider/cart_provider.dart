
import 'package:ezy_mart/models/cart_models.dart';
import 'package:flutter_riverpod/legacy.dart';

final cartProvider = StateNotifierProvider<CartNotifier, Map<String, CartModel>>(
    (ref) {
  return CartNotifier();
});

class CartNotifier extends StateNotifier<Map<String, CartModel>> {
  CartNotifier() : super({});

  void addProductToCart({
    required String productName,
    required int productprice,
    required String categoryName,
    required List imageUrl,
    required int quantity,
    required int inStock,
    required String productId,
    required String productSize,
    required int discount,
    required String description,
  }) {
    if (state.containsKey(productId)) {
      state = {
        ...state,
        productId: CartModel(
          productName: state[productId]!.productName,
          productprice: state[productId]!.productprice,
          categoryName: state[productId]!.categoryName,
          imageUrl: state[productId]!.imageUrl,
          quantity: state[productId]!.quantity + 1,
          inStock: state[productId]!.inStock,
          productId: state[productId]!.productId,
          productSize: state[productId]!.productSize,
          discount: state[productId]!.discount,
          description: state[productId]!.description,
        ),
      };
    }else {
      state = {
        ...state,
        productId: CartModel(
          productName: productName,
          productprice: productprice,
          categoryName: categoryName,
          imageUrl: imageUrl,
          quantity: 1,
          inStock: inStock,
          productId: productId,
          productSize: productSize,
          discount: discount,
          description: description,
        ),
      };
    }
  }
  // function to remove item from cart

  void removeItem(String productId){
    state.remove(productId);
    //notify listeners that state has changed
    state = {...state};
  }

  //funcyion to increment cart item
  void incrementItem(String productId){
    if(state.containsKey(productId)){
      state [productId]!.quantity++;
    }

    //notify listeners that state has changed
    state = {...state};
  }

  //function to decrement cart item
  void decrementItem(String productId){
    if(state.containsKey(productId) ){
      state [productId]!.quantity--;
    }

    //notify listeners that state has changed
    state = {...state};
  }


  void clearCartData(){
    state.clear();
  }
  double calculateTotalAmount(){
    double totalAmount = 0.0;
    state.forEach((key, cartItem) {
      totalAmount += cartItem.quantity * cartItem.discount;
    });
    return totalAmount;
  }
  Map<String, CartModel> get getCartItems => state;
}

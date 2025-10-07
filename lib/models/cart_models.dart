class CartModel {
  final String productName;
  final int productprice;
  final String categoryName;
  final List imageUrl;
   int quantity;
  final int inStock;
  final String productId;
  final String productSize;
  final int discount;
  final String description;

  CartModel({required this.productName, required this.productprice, required this.categoryName, required this.imageUrl, required this.quantity, required this.inStock, required this.productId, required this.productSize, required this.discount, required this.description});
}

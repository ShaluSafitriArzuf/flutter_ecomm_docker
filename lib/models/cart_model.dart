import 'cart_item.dart';

class CartModel {
  final List<CartItem> items;
  final double total;

  CartModel({required this.items, required this.total});

  factory CartModel.fromJson(Map<String, dynamic> json) {
    var itemsJson = json['items'] as List;
    List<CartItem> itemList = itemsJson.map((i) => CartItem.fromJson(i)).toList();

    return CartModel(
      items: itemList,
      total: (json['total'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'items': items.map((i) => i.toJson()).toList(),
      'total': total,
    };
  }
}

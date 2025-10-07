import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ezy_mart/views/screens/nav_screens/widgets/product_item_widget.dart';
import 'package:flutter/material.dart';

class RecommendedProductWidget extends StatelessWidget {
  const RecommendedProductWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final Stream<QuerySnapshot> _productsStream = FirebaseFirestore.instance
        .collection('products')
        .snapshots();

    return StreamBuilder<QuerySnapshot>(
      stream: _productsStream,
      builder: (BuildContext context, AsyncSnapshot<QuerySnapshot> snapshot) {
        if (snapshot.hasError) {
          return const Text('Something went wrong');
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final products = snapshot.data!.docs;
        
        // Split products into two rows
        final firstRow = <QueryDocumentSnapshot>[];
        final secondRow = <QueryDocumentSnapshot>[];
        
        for (int i = 0; i < products.length; i++) {
          if (i % 2 == 0) {
            firstRow.add(products[i]);
          } else {
            secondRow.add(products[i]);
          }
        }

        return Container(
          padding: const EdgeInsets.only(top: 10.0, bottom: 30.0),
          height: 570, 
          child: Column(
            children: [
              // First Row - Horizontally Scrollable
              SizedBox(
                height: 255,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 8.0),
                  itemCount: firstRow.length,
                  itemBuilder: (context, index) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 10.0),
                      child: ProductItemWidget(productData: firstRow[index]),
                    );
                  },
                ),
              ),
              const SizedBox(height: 20), 
              // Second Row - Horizontally Scrollable
              SizedBox(
                height: 255,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 8.0),
                  itemCount: secondRow.length,
                  itemBuilder: (context, index) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 10.0),
                      child: ProductItemWidget(productData: secondRow[index]),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

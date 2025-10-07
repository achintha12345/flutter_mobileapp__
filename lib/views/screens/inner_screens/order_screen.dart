import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class OrderScreen extends StatelessWidget {
  const OrderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final Stream<QuerySnapshot> _ordersStream = FirebaseFirestore.instance
        .collection('orders')
        .where('buyerId', isEqualTo: FirebaseAuth.instance.currentUser!.uid)
        .snapshots();

    return Scaffold(
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(
          MediaQuery.of(context).size.height * 0.20,
        ),

        child: Container(
          width: MediaQuery.of(context).size.width,
          height: 118,
          clipBehavior: Clip.hardEdge,
          decoration: BoxDecoration(
            image: DecorationImage(
              image: AssetImage('assets/icons/banner.jpg'),
              fit: BoxFit.cover,
            ),
          ),
          child: Stack(
            children: [
              Positioned(
                left: 322,
                top: 52,
                child: Stack(
                  children: [
                    Image.asset('assets/icons/not.png', width: 26, height: 25),
                    //ositioned(
                    // top: 0,
                    // right: 0,
                    // child: badges.Badge(
                    // badgeStyle: badges.BadgeStyle(
                    //   badgeColor: Colors.yellow.shade900,
                    //),
                    //badgeContent: Text(
                    //   cartData.length.toString(),
                    // style: TextStyle(
                    //  color: Colors.white,
                    //  fontSize: 10,
                    //  fontWeight: FontWeight.bold,
                    //  ),
                    // ),
                    //),
                    //),
                  ],
                ),
              ),
              Positioned(
                left: 61,
                top: 52,
                child: Text(
                  'My Orders',
                  style: GoogleFonts.lato(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: _ordersStream,
        builder: (BuildContext context, AsyncSnapshot<QuerySnapshot> snapshot) {
          if (snapshot.hasError) {
            return const Text('Something went wrong');
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: const CircularProgressIndicator());
          }

          return ListView.builder(
            itemCount: snapshot.data!.docs.length,
            itemBuilder: (context, index) {
              final orderData = snapshot.data!.docs[index];
              return Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: 25,
                  horizontal: 25,
                ),
                child: InkWell(
                  onTap: () {
                    // Navigate to order details screen
                  },
                  child: Container(
                    width: 325,
                    height: 153,
                    clipBehavior: Clip.antiAlias,
                    decoration: BoxDecoration(),
                    child: SizedBox(
                      width: double.infinity,
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Positioned(
                            left: 0,
                            top: 0,
                            child: Container(
                              width: 336,
                              height: 154,
                              clipBehavior: Clip.antiAlias,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                border: Border.all(color: Color(0xFFEFF0F2)),
                                borderRadius: BorderRadius.circular(9),
                              ),
                              child: Stack(
                                clipBehavior: Clip.none,
                                children: [
                                  Positioned(
                                    left: 13,
                                    top: 9,
                                    child: Container(
                                      width: 78,
                                      height: 78,
                                      clipBehavior: Clip.antiAlias,
                                      decoration: BoxDecoration(
                                        color: Color(0xFFBCC5FF),
                                        borderRadius: BorderRadius.circular(8),

                                      ),
                                      child: Stack(
                                        clipBehavior: Clip.none,
                                        children: [
                                          Positioned(
                                            left: 10,
                                            top: 5,

                                            child: Image.network(orderData['productImage'],
                                                width: 58,
                                                height: 67,
                                                fit: BoxFit.cover,
                                       
                                               ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                            Positioned(
                                    left: 101,
                                    top: 14,
                                    child: SizedBox(
                                      width: 216,
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Expanded(child: SizedBox(
                                            width: double.infinity,
                                            child:Column(
                                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                SizedBox(
                                                  width: double.infinity,
                                                  child:Text(orderData[
                                                    'productName'],
                                                    style: GoogleFonts.getFont(
                                                      'Lato',
                                                      color: Colors.black,
                                                      fontSize: 16,
                                                      fontWeight: FontWeight.w600,
                                                      letterSpacing: 0.2,
                                                    ),
                                                  ),  

                                                ),
                                                SizedBox(
                                                  height: 4,

                                                ),
                                                Align(
                                                  alignment: Alignment.centerLeft,
                                                  child: Text(orderData[
                                                    'category'],
                                                    style: GoogleFonts.getFont(
                                                      'Lato',
                                                      color: Colors.grey,
                                                      fontSize: 14,
                                                      fontWeight: FontWeight.w400,
                                                      letterSpacing: 0.2,
                                                    ),
                                                  ),
                                                ),
                                                SizedBox(
                                                  height: 2,
                                                  child: Text('\$${orderData[
                                                    'price']}',
                                                    style: GoogleFonts.getFont(
                                                      'Lato',
                                                      color: Colors.purple,
                                                      fontSize: 14,
                                                      fontWeight: FontWeight.w600,
                                                      letterSpacing: 0.2,
                                                    ),

                                                ),
                                                ),

                                              ],
                                            ),

                                          )
                                          ),
                                        ],
                                      )
                                    ),
                                  ),
                                  Positioned(
                                    left:13,
                                    top:113,
                                    child: Container(
                                      width: 77,
                                      height: 25,
                                      clipBehavior: Clip.antiAlias,
                                      decoration: BoxDecoration(
                                        color: orderData['deliverd']==true?Color.fromARGB(255, 186, 16, 160) 
                                        :orderData['processing'] == true ? Color.fromARGB(255, 199, 25, 156)
                                        : Color.fromARGB(255, 176, 46, 6),
                                        
                                      ),
                                      child: Stack(
                                        clipBehavior: Clip.none,
                                        children: [
                                          Positioned(
                                            left: 9,
                                            top:3,
                                            child: Text(

                                              orderData['deliverd']==true?'Deliverd':orderData['processing'] == true ? 'Processing' : 'cancelled',
                                              style: GoogleFonts.getFont(
                                                'Lato',
                                                color: Colors.white,
                                                fontSize: 12,
                                                fontWeight: FontWeight.w600,
                                                height: 1.3,
                                              ),
                                          
                                            ),
                                          ),
                                          
                                        ],
                                      )
                                    ),
                                  ),
                                  Positioned(
                                    left: 275,
                                    top: 16,
                                    child:Container(
                                      width: 20,
                                      height: 20,
                                      clipBehavior: Clip.antiAlias,
                                      decoration: BoxDecoration(
                                      ),
                                      child: Stack(
                                        clipBehavior: Clip.none,
                                        children: [
                                          Positioned(
                                            left: 0,
                                            top: 0,
                                            child: Image.asset('assets/icons/delete.png',),
                                            width: 20,
                                            height: 20,
                                            ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}


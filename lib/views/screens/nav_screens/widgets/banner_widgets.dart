import 'package:cached_network_image/cached_network_image.dart';
import 'package:ezy_mart/controllers/banner_cotroller.dart';
import 'package:flutter/material.dart';
import 'dart:async';

class BannerWidgets extends StatefulWidget {
  const BannerWidgets({super.key});

  @override
  State<BannerWidgets> createState() => _BannerWidgetsState();
}

class _BannerWidgetsState extends State<BannerWidgets> {
  final BannerController bannerController = BannerController();
  late PageController _pageController;
  Timer? _timer;
  int _currentPage = 0;
  List<String> _cachedBanners = [];
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: 0);
    _currentPage = 0;
  }

  void _startAutoScroll() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 5), (timer) {
      if (_pageController.hasClients && _cachedBanners.isNotEmpty) {
        _currentPage++;
        _pageController.animateToPage(
          _currentPage,
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Container(
        width: MediaQuery.of(context).size.width,
        height: 170,
        decoration: BoxDecoration(
          color: const Color(0xFFF7F7F7),
          boxShadow: [
            BoxShadow(
              // ignore: deprecated_member_use
              color: Colors.grey.withOpacity(0.2),
              spreadRadius: 2,
              blurRadius: 10,
              offset: const Offset(0, 2), // changes position of shadow
            ),
          ],
        ),
        child: StreamBuilder<List<String>>(
          stream: bannerController.getBannerUrls(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(color: Colors.blue),
              );
            } else if (snapshot.hasError) {
              return Icon(Icons.error);
            } else if (!snapshot.hasData ||
                snapshot.data == null ||
                snapshot.data!.isEmpty) {
              return Center(
                child: Text(
                  'No banners available',
                  style: TextStyle(color: Colors.grey, fontSize: 18),
                ),
              );
            } else {
              final bannerList = snapshot.data!;
              
              // Cache banners on first load
              if (!_isInitialized && bannerList.isNotEmpty) {
                _cachedBanners = List.from(bannerList);
                _isInitialized = true;
                Future.delayed(Duration.zero, () {
                  _startAutoScroll();
                });
              }
              
              // Use cached banners for display
              final displayBanners = _cachedBanners.isNotEmpty ? _cachedBanners : bannerList;
              
              return Stack(
                alignment: Alignment.bottomCenter,
                children: [
                  PageView.builder(
                    controller: _pageController,
                    onPageChanged: (index) {
                      setState(() {
                        _currentPage = index;
                      });
                    },
                    itemBuilder: (context, index) {
                      final actualIndex = index % displayBanners.length;
                      return CachedNetworkImage(
                        imageUrl: displayBanners[actualIndex],
                        fit: BoxFit.cover,
                        placeholder: (context, url) =>
                            const Center(child: CircularProgressIndicator()),
                        errorWidget: (context, url, error) =>
                            const Icon(Icons.error),
                      );
                    },
                  ),
                  buildPageIndicator(displayBanners.length),
                ],
              );
            }
          },
        ),
      ),
    );
  }

  Widget buildPageIndicator(int pageCount) {
    return Container(
      margin: EdgeInsets.only(bottom: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(pageCount, (index) {
          return Container(
            width: 8.0,
            height: 8.0,
            margin: const EdgeInsets.symmetric(horizontal: 4),
            decoration: BoxDecoration(
              color: _currentPage % pageCount == index
                  ? Colors.deepPurple
                  : Colors.grey.withOpacity(0.5),
              shape: BoxShape.circle,
            ),
          );
        }),
      ),
    );
  }
}

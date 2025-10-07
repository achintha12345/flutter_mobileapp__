import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:ezy_mart/views/screens/offline_screen.dart';
import 'package:flutter/material.dart';

class ConnectivityWrapper extends StatefulWidget {
  final Widget child;

  const ConnectivityWrapper({super.key, required this.child});

  @override
  State<ConnectivityWrapper> createState() => _ConnectivityWrapperState();
}

class _ConnectivityWrapperState extends State<ConnectivityWrapper> {
  late List<ConnectivityResult> _connectionStatus = [ConnectivityResult.none];
  final Connectivity _connectivity = Connectivity();
  late Stream<List<ConnectivityResult>> _connectivityStream;

  @override
  void initState() {
    super.initState();
    _initConnectivity();
    _connectivityStream = _connectivity.onConnectivityChanged;
  }

  Future<void> _initConnectivity() async {
    late List<ConnectivityResult> result;
    try {
      result = await _connectivity.checkConnectivity();
    } catch (e) {
      result = [ConnectivityResult.none];
    }

    if (!mounted) {
      return Future.value(null);
    }

    setState(() {
      _connectionStatus = result;
    });
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<ConnectivityResult>>(
      stream: _connectivityStream,
      builder: (context, snapshot) {
        if (snapshot.hasData) {
          _connectionStatus = snapshot.data!;
        }

        // Show offline screen if no connection
        if (_connectionStatus.contains(ConnectivityResult.none) ||
            _connectionStatus.isEmpty) {
          return const OfflineScreen();
        }

        // Show main app if connected
        return widget.child;
      },
    );
  }
}

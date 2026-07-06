import 'dart:async';
import 'package:get/get.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:stors_admin_panel/data/stor/controller/sync_manager.dart';

class NetworkManager extends GetxController {
  static NetworkManager get instance => Get.find();

  final Connectivity _connectivity = Connectivity();

  final RxBool isConnected = true.obs;

  final RxBool wasDisconnected = false.obs;

  late StreamSubscription _sub;

  @override
  void onInit() {
    super.onInit();

    _sub = _connectivity.onConnectivityChanged.listen((result) {
      final connected = !result.contains(ConnectivityResult.none);

      isConnected.value = connected;

      if (!connected) {
        wasDisconnected.value = true;
      } else {
        if (wasDisconnected.value) {
          SyncManager.instance.syncPendingTasks();
          wasDisconnected.value = false;
        }
      }
    });
  }

  @override
  void onClose() {
    _sub.cancel();
    super.onClose();
  }
}




/*
/// Manages the network connectivity status and provides methods to check and handle connectivity changes.
class NetworkManager extends GetxController {
  static NetworkManager get instance => Get.find();

  final Connectivity _connectivity = Connectivity();
  late StreamSubscription<List<ConnectivityResult>> _connectivitySubscription;
  final RxList<ConnectivityResult> _connectionStatus =
      <ConnectivityResult>[].obs;

  final RxBool isConnected = true.obs;

  /// Initialize the network manager and set up a stream to continually check the connection status.
  @override
  void onInit() {
    super.onInit();
    _connectivitySubscription = _connectivity.onConnectivityChanged.listen(
      _updateConnectionStatus,
    );
  }

  /// Update the connection status based on changes in connectivity and show a relevant popup for no internet connection.

  Future<void> _updateConnectionStatus(List<ConnectivityResult> result) async {
    _connectionStatus.value = result;

    final connected = !result.contains(ConnectivityResult.none);

    isConnected.value = connected;

    if (!connected) {
      if (Get.context != null) {
        TLoaders.customToast(message: 'لا يوجد اتصال بالإنترنت');
      }
    }
  }

  /*Future<void> _updateConnectionStatus(List<ConnectivityResult> result) async {
    _connectionStatus.value = result;
    if (result.contains(ConnectivityResult.none)) {
      if (Get.context != null) {
        TLoaders.customToast(message: 'لا يوجد اتصال بالإنترنت');
      }
    }
  }*/

  /// Check the internet connection status.
  /// Returns `true` if connected, `false` otherwise.
  Future<bool> isConnectedCheckNow() async {
    try {
      final result = await _connectivity.checkConnectivity();
      if (result.any((element) => element == ConnectivityResult.none)) {
        return false;
      } else {
        return true;
      }
    } on PlatformException catch (_) {
      return false;
    }
  }

  /// Dispose or close the active connectivity stream.
  @override
  void onClose() {
    super.onClose();
    _connectivitySubscription.cancel();
  }
}
*/
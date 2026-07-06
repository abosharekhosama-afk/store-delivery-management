import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:stors_admin_panel/data/reposity/repositories.authentication/authentication_repository.dart';
import 'package:stors_admin_panel/data/reposity/store_reposity.dart';
import 'package:stors_admin_panel/features/features_authintication/models/address_model.dart';
import 'package:stors_admin_panel/features/features_authintication/models/user_stor_model.dart';
import 'package:stors_admin_panel/features/features_authintication/models/wallet_model.dart';
import 'package:stors_admin_panel/utils/constants/enums.dart';
import 'package:stors_admin_panel/utils/constants/image_strings.dart';
import 'package:stors_admin_panel/utils/helpers/network_manager.dart';
import 'package:stors_admin_panel/utils/popups/full_screen_loader.dart';
import 'package:stors_admin_panel/utils/popups/loaders.dart';

class LoginController extends GetxController {
  static LoginController get instance => Get.find();
  final localStorage = GetStorage();
  final email = TextEditingController();
  final password = TextEditingController();
  GlobalKey<FormState> loginFormKey = GlobalKey<FormState>();
  final rememberMe = false.obs;
  final hidePassword = true.obs;

  @override
  void onInit() {
    email.text = localStorage.read("REMEMBER_ME_EMAIL") ?? "";
    password.text = localStorage.read("REMEMBER_ME_PASSWORD") ?? "";
    super.onInit();
  }

  Future<void> emailAndpasswordLoginin() async {
    try {
      // Validate inputs before showing the loading indicator.
      if (!loginFormKey.currentState!.validate()) {
        return;
      }
      TFullScreenLoader.openLoadingDialog(
        "Logging tou in...",
        TImages.docerAnimation,
      );

      final isConected = NetworkManager.instance.isConnected();
      if (!isConected) {
        TFullScreenLoader.stopLoading();
        return;
      }

      if (rememberMe.value) {
        localStorage.write("REMEMBER_ME_EMAIL", email.text.trim());
        localStorage.write("REMEMBER_ME_PASSWORD", password.text.trim());
      }

      await AuthenticationRepository.instance.loginWithEmailAndPassword(
        email.text.trim(),
        password.text.trim(),
      );
      TFullScreenLoader.stopLoading();
      AuthenticationRepository.instance.screenRedirect();
    } catch (e) {
      TFullScreenLoader.stopLoading();
      TLoaders.errorSnackBar(title: "On Snap!", message: e.toString());
    }
  }

  Future<void> googleSignIn() async {
    try {
      // 1. تحقق من الاتصال بالإنترنت أولاً
      final isConected = NetworkManager.instance.isConnected();
      if (!isConected) {
        TLoaders.warningSnackBar(
          title: "لا يوجد اتصال",
          message: "يرجى التحقق من اتصالك بالإنترنت والمحاولة مرة أخرى.",
        );
        return;
      }

      // 2. افتح نافذة التحميل بأمان
      TFullScreenLoader.openLoadingDialog(
        "جارٍ تسجيل الدخول باستخدام Google...",
        TImages.docerAnimation,
      );

      // 3. استدعاء دالة تسجيل الدخول من الـ Repository
      final storCredentials = await AuthenticationRepository.instance
          .signInWithGoogle();

      // 4. إذا تمت العملية بنجاح، نتحقق إن كان مستخدماً جديداً لحفظ بياناته
      if (storCredentials != null && storCredentials.user != null) {
        final isNewUser =
            storCredentials.additionalUserInfo?.isNewUser ?? false;

        if (isNewUser) {
          final newStore = StoreModel(
            storeId: storCredentials.user!.uid,
            firstName:
                storCredentials.user!.displayName?.split(' ').first ?? "",
            lastName: storCredentials.user!.displayName?.split(' ').last ?? "",
            storName: "",
            banckAcountNumber: "",
            email: storCredentials.user!.email ?? "",
            phoneNumber: storCredentials.user!.phoneNumber ?? "",
            profilePicture: storCredentials.user!.photoURL ?? "",
            storeLogo: "",
            storeBanner: "",
            storeDescription: "",
            addressModel: AddressModel.empty(),
            isOpen: true,
            workingHours: null,
            storeStatus: StoreStatus.pending,
            isVerified: false,
            commissionRate: 0.0,
            totalSales: 0.0,
            rating: 0.0,
            wallet: WalletModel(),
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
          );

          // التأكد من حقن الـ Repository وحفظ السجل
          if (!Get.isRegistered<StoreRepository>()) Get.put(StoreRepository());
          await StoreRepository.instance.saveStoreRecord(newStore);
        }
      }

      // 5. إغلاق اللودر والتوجيه للشاشة الرئيسية
      TFullScreenLoader.stopLoading();
      AuthenticationRepository.instance.screenRedirect();
    } catch (e) {
      // إغلاق اللودر في حال الفشل حتى لا تعلَق الشاشة للمستخدم
      TFullScreenLoader.stopLoading();
      TLoaders.errorSnackBar(
        title: "خطأ في تسجيل الدخول",
        message: e.toString(),
      );
    }
  }

  /*
  Future<void> googleSignIn() async {
    try {
      // 1. التحقق من الإنترنت
      final isConnected = await NetworkManager.instance.isConnected();
      if (!isConnected) return;

      // 2. بدء التحميل
      TFullScreenLoader.openLoadingDialog(
        "جاري تسجيل الدخول...",
        TImages.docerAnimation,
      );

      // 3. تنفيذ تسجيل الدخول بجوجل
      final userCredentials = await AuthenticationRepository.instance
          .signInWithGoogle();

      // إذا ألغى المستخدم تسجيل الدخول
      if (userCredentials == null) {
        TFullScreenLoader.stopLoading();
        return;
      }

      // 4. التحقق إذا كان المستخدم جديداً لحفظ بياناته (أو تحديثها)
      final storeRepository = Get.put(StoreRepository());

      // ملاحظة: دالة saveStoreRecord يجب أن تحتوي داخلياً على فحص
      // if (!doc.exists) لضمان عدم المسح فوق البيانات القديمة
      await storeRepository.saveStoreRecord(userCredentials);

      TFullScreenLoader.stopLoading();

      // 5. التوجيه للشاشة المناسبة
      AuthenticationRepository.instance.screenRedirect();
    } catch (e) {
      TFullScreenLoader.stopLoading();
      TLoaders.errorSnackBar(title: "عذراً!", message: e.toString());
    }
  }
*/
  /*
  Future<void> googleSignIn() async {
    try {
      TFullScreenLoader.openLoadingDialog(
        "Logging tou in...",
        TImages.docerAnimation,
      );

      final isConected = await NetworkManager.instance.isConnected();
      if (!isConected) {
        TFullScreenLoader.stopLoading();
        return;
      }
      final storCredentials = await AuthenticationRepository.instance
          .signInWithGoogle();
      final storeRepository = StoreRepository.instance;

      await storeRepository.saveStoreRecord(storCredentials);
      TFullScreenLoader.stopLoading();
      AuthenticationRepository.instance.screenRedirect();
    } catch (e) {
      TFullScreenLoader.stopLoading();
      TLoaders.errorSnackBar(title: "Oh Snap", message: e.toString());
    }
  }
*/
}

class AppConstants {
  // ===============================
  // BASE
  // ===============================
  static const String apiBaseUrl = 'http://172.20.10.2:5001';

  // ===============================
  // AUTH
  // ===============================
  static const String auth = '/auth';
  static const String registerStart = '$auth/register-start';
  static const String registerConfirm = '$auth/register-confirm';
  static const String verifyOtp = '$auth/verify-otp';
  static const String login = '$auth/login';

  // ===============================
  // USER
  // ===============================
  static const String user = '/user';

  static const String userProfile = '$user/profile';
  static const String userProfileAvatar = '$user/profile/avatar';
  static const String userAddresses = '$user/addresses';
  static const String userAddressImages = '$user/address-images';

  // ===============================
  // LOCATION ✅ (อยู่นอก user)
  // ===============================
  static const String locations = '/locations';

  static const String locationsProvinces = '$locations/provinces';
  static const String locationsDristics = '$locations/dristics';
  static const String locationsVillages = '$locations/villages';

  // ===============================
  // MAID
  // ===============================
  static const String maid = '/maid';

  static const String maidProfile = '$maid/profile';
  static const String maidKyc = '$maid/kyc';
  static const String maidLocation = '$maid/location';
}
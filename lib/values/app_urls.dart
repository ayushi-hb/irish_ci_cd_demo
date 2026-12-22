class AppUrls {
  static const String baseUrl = 'http://192.168.29.34:9000/api/';
  static const String baseImageUrl = 'http://192.168.29.34:9000/';
   static String login = '$baseUrl${'login'}';
        static String signUpEmailVerify = '$baseUrl${'sendemailOTP'}';
        static String signUp = '$baseUrl${'signup'}';
        static String forgotpassSendOTP = '$baseUrl${'forgotpassSendOTP'}';
        static String resetPassword = '$baseUrl${'resetPassword'}';
                static String hotelDetail = '$baseUrl${'addHotel'}';
                static String deleteHotelApi = '$baseUrl${'deleteHotel/'}';

   static String packageDetailApi = '$baseUrl${'addPackage'}';
                static String deletePackageApi = '$baseUrl${'deletePackage/'}';

}

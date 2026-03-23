class NetworkEndPoints {
  final String _baseUrl = "https://canbridge.devarch-digital.com/api";
  final String _getGigs = "/customer/packages";
  final String _updateProfilePicture =
      "/customer/profile/update-profile-picture";
  final String _login = "/customer/auth/login";
  final String _register = "/customer/auth/register";
  final String _logout = "/customer/logout";
  final String _user = "/customer/user";
  final String _googleSignIn = "/customer/google/login";
  final String _bookService = "/customer/order/book/";
  final String _getAllOrders = "/customer/order";
  final String _getOrdersDetails = "/customer/order/";
  final String _getUpdateProfile = "/customer/profile/update-profile";
  final String _getOrderReview = "/customer/feedback";
  final String _getProviderReviews = "/customer/feedback/provider/";
  final String _getCategories = "/common/categories";

  ///Getters
  String getLoginEndPoint() => '$_baseUrl$_login';

  String getGigsEndPoint() => '$_baseUrl$_getGigs';

  String getRegisterEndPoint() => '$_baseUrl$_register';

  String getLogoutEndPoint() => '$_baseUrl$_logout';

  String getUserEndPoint() => '$_baseUrl$_user';

  String getGoogleSignInEndPoint() => '$_baseUrl$_googleSignIn';

  String getUpdateProfilePictureEndPoint() => '$_baseUrl$_updateProfilePicture';

  String getBookServiceEndPoint() => '$_baseUrl$_bookService';

  String getAllOrdersEndPoint() => '$_baseUrl$_getAllOrders';

  String getOrderDetailsEndPoint() => '$_baseUrl$_getOrdersDetails';

  String getUpdateProfileEndPoint() => '$_baseUrl$_getUpdateProfile';

  String getOrderReview() => '$_baseUrl$_getOrderReview';

  String getCategoriesEndPoint() => '$_baseUrl$_getCategories';

  String getProviderReview({required String id}) =>
      '$_baseUrl$_getProviderReviews$id';
}

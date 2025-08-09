
import 'package:task_manager/utils/local_storage/storage_utility.dart';

/// live URL
String appApiBaseUrl = "https://appapi.bigbangcrackers.com/api/";

/// test mode base url
// String appApiBaseUrl = 'https://crackers-app-two.vercel.app/api/';
String appImageBaseUrl = '';

/// keys and value
String authTokenKey = 'AUTH_TOKEN';
String userIdKey = 'USER_ID';
String userCartKey = "USER_CART";
String userWishlistKey = "USER_WISHLIST";
String profileStatusKey = 'PROFILE_STATUS';
String isFirstTimeOnboardKey = 'FIRST_TIME_ONBOARD';
String? authToken;
String? userId;
String? profileStatus;

/// single tone instance
StorageService storageService = StorageService();

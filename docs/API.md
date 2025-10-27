# API Documentation

This document provides comprehensive documentation for all API endpoints, repositories, and providers used in the Ventaza Customer app.

## Table of Contents

- [Overview](#overview)
- [Authentication](#authentication)
- [API Structure](#api-structure)
- [Repositories](#repositories)
- [Providers](#providers)
- [Error Handling](#error-handling)
- [Response Formats](#response-formats)

## Overview

The Ventaza Customer app uses a repository pattern to handle API calls, with providers managing state and business logic. All API communications are handled through the `sendApiRequest` utility function.

### Base Configuration

```dart
// Base API configuration in lib/helper/utils/apiAndParams.dart
static String baseUrl = "YOUR_API_BASE_URL";
```

## Authentication

### Login API

**Repository**: `loginApi.dart`

#### Email/Password Login
```dart
Future<Map<String, dynamic>> getLoginApi({
  required BuildContext context,
  required Map<String, dynamic> params
})
```

**Parameters**:
- `id`: Email address or phone number
- `type`: "email", "phone", "google", or "apple"
- `password`: User password (for email/phone login)
- `platform`: "android" or "ios"
- `fcmToken`: Firebase Cloud Messaging token

#### Social Login (Google/Apple)
```dart
Future<Map<String, dynamic>> getSocialLoginApi({
  required BuildContext context,
  required Map<String, dynamic> params
})
```

### Registration API

```dart
Future<Map<String, dynamic>> getRegisterApi({
  required BuildContext context,
  required Map<String, dynamic> params
})
```

**Parameters**:
- `first_name`: User's first name
- `last_name`: User's last name
- `email`: Email address
- `mobile`: Phone number
- `password`: User password
- `country_code`: Country code for phone

### User Verification

```dart
Future<Map<String, dynamic>> getUserVerifyApi({
  required BuildContext context,
  required Map<String, String> params
})
```

## User Management

### User Profile API

**Repository**: `userDetailApi.dart`

#### Get User Details
```dart
Future<Map<String, dynamic>> getUserDetailApi({
  required BuildContext context,
  required Map<String, dynamic> params
})
```

#### Update Profile
```dart
Future<Map<String, dynamic>> updateUserApi({
  required BuildContext context,
  required Map<String, dynamic> params
})
```

**Repository**: `updateProfileApi.dart`

### Delete Account
```dart
Future<Map<String, dynamic>> deleteUserAccountApi({
  required BuildContext context,
  required Map<String, dynamic> params
})
```

## Product Management

### Product API

**Repository**: `productApi.dart`

#### Get Product List
```dart
Future<Map<String, dynamic>> getProductListApi({
  required BuildContext context,
  required Map<String, dynamic> params
})
```

**Parameters**:
- `limit`: Number of products per page
- `offset`: Pagination offset
- `category_id`: Filter by category
- `brand_id`: Filter by brand
- `seller_id`: Filter by seller
- `sort`: Sort order (price_low_to_high, price_high_to_low, etc.)

#### Get Product Details
```dart
Future<Map<String, dynamic>> getProductDetailApi({
  required BuildContext context,
  required Map<String, dynamic> params
})
```

**Parameters**:
- `id`: Product ID
- `user_id`: Current user ID (optional)

#### Product Search
```dart
Future<Map<String, dynamic>> getProductSearchApi({
  required BuildContext context,
  required Map<String, dynamic> params
})
```

**Parameters**:
- `search`: Search query
- `limit`: Results limit
- `offset`: Pagination offset

## Category Management

### Category API

**Repository**: `categoryApi.dart`

#### Get Categories
```dart
Future<Map<String, dynamic>> getCategoriesApi({
  required BuildContext context,
  required Map<String, dynamic> params
})
```

#### Get Category Products
```dart
Future<Map<String, dynamic>> getCategoryProductsApi({
  required BuildContext context,
  required Map<String, dynamic> params
})
```

## Brand Management

### Brand API

**Repository**: `brandApi.dart`

#### Get Brands
```dart
Future<Map<String, dynamic>> getBrandsApi({
  required BuildContext context,
  required Map<String, dynamic> params
})
```

#### Get Brand Products
```dart
Future<Map<String, dynamic>> getBrandProductsApi({
  required BuildContext context,
  required Map<String, dynamic> params
})
```

## Cart Management

### Cart API

**Repository**: `cartApi.dart`

#### Add to Cart
```dart
Future<Map<String, dynamic>> addToCartApi({
  required BuildContext context,
  required Map<String, dynamic> params
})
```

**Parameters**:
- `user_id`: User ID
- `product_id`: Product ID
- `product_variant_id`: Variant ID
- `qty`: Quantity

#### Update Cart
```dart
Future<Map<String, dynamic>> updateCartApi({
  required BuildContext context,
  required Map<String, dynamic> params
})
```

#### Remove from Cart
```dart
Future<Map<String, dynamic>> removeFromCartApi({
  required BuildContext context,
  required Map<String, dynamic> params
})
```

#### Get Cart List
```dart
Future<Map<String, dynamic>> getCartListApi({
  required BuildContext context,
  required Map<String, dynamic> params
})
```

## Address Management

### Address API

**Repository**: `addressApi.dart`

#### Get Addresses
```dart
Future<Map<String, dynamic>> getAddressApi({
  required BuildContext context,
  required Map<String, dynamic> params
})
```

#### Add Address
```dart
Future<Map<String, dynamic>> addAddressApi({
  required BuildContext context,
  required Map<String, dynamic> params
})
```

**Parameters**:
- `user_id`: User ID
- `name`: Address name/label
- `mobile`: Contact number
- `address`: Full address
- `area`: Area/locality
- `landmark`: Landmark
- `city`: City
- `pincode`: PIN/ZIP code
- `state`: State
- `country`: Country
- `latitude`: GPS latitude
- `longitude`: GPS longitude
- `type`: Address type (home, office, other)

#### Update Address
```dart
Future<Map<String, dynamic>> updateAddressApi({
  required BuildContext context,
  required Map<String, dynamic> params
})
```

#### Delete Address
```dart
Future<Map<String, dynamic>> deleteAddressApi({
  required BuildContext context,
  required Map<String, dynamic> params
})
```

## Order Management

### Orders API

**Repository**: `ordersApi.dart`

#### Get Orders
```dart
Future<Map<String, dynamic>> getOrdersApi({
  required BuildContext context,
  required Map<String, dynamic> params
})
```

**Parameters**:
- `user_id`: User ID
- `limit`: Number of orders per page
- `offset`: Pagination offset
- `status`: Order status filter

#### Get Order Details
```dart
Future<Map<String, dynamic>> getOrderDetailApi({
  required BuildContext context,
  required Map<String, dynamic> params
})
```

### Place Order API

**Repository**: `placeOrderApi.dart`

```dart
Future<Map<String, dynamic>> placeOrderApi({
  required BuildContext context,
  required Map<String, dynamic> params
})
```

**Parameters**:
- `user_id`: User ID
- `address_id`: Delivery address ID
- `payment_method`: Payment method
- `delivery_time`: Preferred delivery time
- `promo_code`: Applied promo code (optional)
- `wallet_balance`: Wallet amount to use
- `total`: Order total amount

### Order Invoice

**Repository**: `orderInvoiceApi.dart`

```dart
Future<Map<String, dynamic>> getOrderInvoiceApi({
  required BuildContext context,
  required Map<String, dynamic> params
})
```

## Payment Management

### Payment Methods

**Repository**: `paymentMethodsSettingsApi.dart`

```dart
Future<Map<String, dynamic>> getPaymentMethodsSettingsApi({
  required BuildContext context,
  required Map<String, dynamic> params
})
```

### Transaction Management

**Repository**: `transactionApi.dart`

#### Get Transactions
```dart
Future<Map<String, dynamic>> getTransactionApi({
  required BuildContext context,
  required Map<String, dynamic> params
})
```

#### Add Transaction
**Repository**: `addTransactionApi.dart`

```dart
Future<Map<String, dynamic>> addTransactionApi({
  required BuildContext context,
  required Map<String, dynamic> params
})
```

### Wallet Management

**Repository**: `walletApis.dart`

#### Get Wallet History
```dart
Future<Map<String, dynamic>> getWalletHistoryApi({
  required BuildContext context,
  required Map<String, dynamic> params
})
```

#### Add Wallet Balance
```dart
Future<Map<String, dynamic>> addWalletBalanceApi({
  required BuildContext context,
  required Map<String, dynamic> params
})
```

## Promo Codes

### Promo Code API

**Repository**: `promoCodeApi.dart`

#### Get Promo Codes
```dart
Future<Map<String, dynamic>> getPromoCodesApi({
  required BuildContext context,
  required Map<String, dynamic> params
})
```

#### Validate Promo Code
```dart
Future<Map<String, dynamic>> validatePromoCodeApi({
  required BuildContext context,
  required Map<String, dynamic> params
})
```

## Notifications

### Notification API

**Repository**: `notificationApi.dart`

```dart
Future<Map<String, dynamic>> getNotificationApi({
  required BuildContext context,
  required Map<String, dynamic> params
})
```

### Notification Settings

**Repository**: `notificationSettingsApi.dart`

#### Get Settings
```dart
Future<Map<String, dynamic>> getAppNotificationSettingsRepository({
  required Map<String, dynamic> params,
  required BuildContext context
})
```

#### Update Settings
```dart
Future<Map<String, dynamic>> updateAppNotificationSettingsRepository({
  required Map<String, dynamic> params,
  required BuildContext context
})
```

## Location Services

### City by Location

**Repository**: `cityByLatLongApi.dart`

```dart
Future<Map<String, dynamic>> getCityByLatLongApi({
  required BuildContext context,
  required Map<String, dynamic> params
})
```

**Parameters**:
- `latitude`: GPS latitude
- `longitude`: GPS longitude

### Country API

**Repository**: `countryApi.dart`

```dart
Future<Map<String, dynamic>> getCountryApi({
  required BuildContext context,
  required Map<String, dynamic> params
})
```

## App Settings

### Settings API

**Repository**: `appSettingsApi.dart`

```dart
Future<Map<String, dynamic>> getAppSettingsApi({
  required BuildContext context,
  required Map<String, dynamic> params
})
```

### Language API

**Repository**: `appLanguageApi.dart`

#### Get System Languages
```dart
Future getSystemLanguageApi({
  required BuildContext context,
  required Map<String, dynamic> params
})
```

#### Get Available Languages
```dart
Future getAvailableLanguagesApi({
  required BuildContext context,
  required Map<String, dynamic> params
})
```

## Ratings & Reviews

### Ratings API

**Repository**: `ratingsAndReview.dart`

#### Get Product Ratings
```dart
Future<Map<String, dynamic>> getProductRatingsApi({
  required BuildContext context,
  required Map<String, dynamic> params
})
```

#### Add Rating
```dart
Future<Map<String, dynamic>> addProductRatingApi({
  required BuildContext context,
  required Map<String, dynamic> params
})
```

**Parameters**:
- `user_id`: User ID
- `product_id`: Product ID
- `rating`: Rating value (1-5)
- `review`: Review text
- `images`: Review images (optional)

## Seller Management

### Seller API

**Repository**: `sellerApi.dart`

```dart
Future getSellerList({
  required BuildContext context,
  required Map<String, String> params
})
```

## FAQ

### FAQ API

**Repository**: `faqApi.dart`

```dart
Future<Map<String, dynamic>> getFaqApi({
  required BuildContext context,
  required Map<String, dynamic> params
})
```

## Home Screen Data

### Home Screen API

**Repository**: `homeScreenApi.dart`

```dart
Future<Map<String, dynamic>> getHomeScreenDataApi({
  required BuildContext context,
  required Map<String, dynamic> params
})
```

## Time Slots

### Time Slot Settings

**Repository**: `timeSlotSettingsApi.dart`

```dart
Future<Map<String, dynamic>> getTimeSlotSettingsApi({
  required BuildContext context,
  required Map<String, dynamic> params
})
```

## Live Order Tracking

### Order Tracking API

**Repository**: `liveOrderTrackingApi.dart`

```dart
Future<Map<String, dynamic>> getLiveOrderTrackingApi({
  required BuildContext context,
  required Map<String, dynamic> params
})
```

## FCM Registration

### Register FCM Key

**Repository**: `registerFcmKey.dart`

```dart
Future<Map<String, dynamic>> registerFcmKeyApi({
  required BuildContext context,
  required Map<String, dynamic> params
})
```

## Error Handling

### Common Error Responses

```json
{
  "status": "0",
  "message": "Error message",
  "data": {}
}
```

### Success Response Format

```json
{
  "status": "1",
  "message": "Success message",
  "data": {
    // Response data
  }
}
```

### HTTP Status Codes

- `200`: Success
- `400`: Bad Request
- `401`: Unauthorized
- `403`: Forbidden
- `404`: Not Found
- `500`: Internal Server Error

## Provider State Management

### Key Providers

1. **UserProfileProvider**: Manages user authentication and profile data
2. **CartListProvider**: Handles cart operations and state
3. **ProductListProvider**: Manages product listing and filtering
4. **AddressListProvider**: Handles address management
5. **OrderProvider**: Manages order operations
6. **PaymentMethodsProvider**: Handles payment method selection
7. **NotificationProvider**: Manages notifications

### Provider Usage Example

```dart
// Using a provider in a widget
Consumer<UserProfileProvider>(
  builder: (context, userProvider, child) {
    return userProvider.isLoading
        ? CircularProgressIndicator()
        : UserProfileWidget(user: userProvider.currentUser);
  },
)
```

## API Request Utility

### sendApiRequest Function

```dart
Future<String> sendApiRequest({
  required String apiName,
  required Map<String, dynamic> params,
  required bool isPost,
  required BuildContext context,
  bool isRequestedForInvoice = false,
}) async {
  // Implementation handles:
  // - HTTP request configuration
  // - Authentication headers
  // - Error handling
  // - Response parsing
}
```

## Best Practices

1. **Always handle errors** in try-catch blocks
2. **Use proper loading states** in UI
3. **Validate parameters** before API calls
4. **Cache responses** when appropriate
5. **Handle network connectivity** issues
6. **Implement proper timeout** handling
7. **Use pagination** for large data sets

## Testing

### API Testing

```dart
// Example test for login API
testWidgets('Login API test', (WidgetTester tester) async {
  final result = await getLoginApi(
    context: context,
    params: {
      'id': 'test@example.com',
      'password': 'password123',
      'type': 'email',
      'platform': 'android',
    },
  );
  
  expect(result['status'], '1');
});
```

---

**Last Updated**: $(date)
**Version**: 1.0.0
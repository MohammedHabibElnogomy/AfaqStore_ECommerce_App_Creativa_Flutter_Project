// lib/core/constants/app_strings.dart

/// All user-facing text strings for localization-readiness.
class AppStrings {
  AppStrings._();

  // App
  static const String appName = 'Afaq Store';
  static const String appTagline = 'Curated Tech & Everyday Gear';
  static const String appVersion = 'Version 1.0.0';

  // Onboarding
  static const String onboarding1Title = 'Discover Curated\nTech & Lifestyle Gear';
  static const String onboarding1Subtitle =
      'Shop verified headphones, wearables, and everyday carry with free 2-day express shipping and instant order tracking.';
  static const String onboarding2Title = 'Shop with Total\nConfidence';
  static const String onboarding2Subtitle =
      'Authentic products sourced directly from trusted makers with real customer reviews and easy returns.';
  static const String onboarding3Title = 'Fast & Free\nExpress Delivery';
  static const String onboarding3Subtitle =
      'Get your favorites delivered straight to your door with free express shipping on orders over \$50.';
  static const String getStarted = 'Get Started';
  static const String continueToSignIn = 'Continue to Sign In';
  static const String skip = 'Skip';
  static const String next = 'Next';

  // Auth
  static const String welcomeBack = 'Welcome back';
  static const String loginSubtitle = 'Sign in to your Afaq Store account';
  static const String createAccount = 'Create Account';
  static const String registerSubtitle =
      'Join Afaq Store for curated tech & lifestyle gear';
  static const String emailLabel = 'Email';
  static const String emailHint = 'you@afaqstore.co';
  static const String passwordLabel = 'Password';
  static const String passwordHint = 'Enter your password';
  static const String confirmPasswordLabel = 'Confirm Password';
  static const String confirmPasswordHint = 'Re-enter your password';
  static const String fullNameLabel = 'Full Name';
  static const String fullNameHint = 'Enter your full name';
  static const String login = 'Sign In';
  static const String register = 'Create Account';
  static const String alreadyHaveAccount = 'Already have an account? ';
  static const String dontHaveAccount = 'New to Afaq Store? ';
  static const String signIn = 'Sign In';
  static const String signUp = 'Create an account';
  static const String forgotPassword = 'Forgot password?';
  static const String orContinueWith = 'or continue with';
  static const String logout = 'Sign Out';
  static const String logoutConfirm =
      'Are you sure you want to sign out of Afaq Store?';

  // Email Verification (4-digit OTP via Auth API)
  static const String verificationHeader = 'VERIFICATION';
  static const String verifyYourEmail = 'Verify Your Email';
  static const String enterOtpPrefix = 'Enter the 4-digit code sent to ';
  static const String didntReceiveCode = "Didn't receive the code? ";
  static const String resendCode = 'Resend code';
  static const String verifyAndContinue = 'Verify & Continue';
  static const String changeEmailAddress = 'Change email address';
  static const String enterCompleteOtp =
      'Please enter all 4 digits of the verification code.';
  static const String otpResentSuccess =
      'A new verification code has been sent to your email.';
  static const String verificationEmailSent =
      'Verification code sent! Please check your inbox.';
  static const String verificationEmailPending =
      'Please enter the verification code sent to your email.';
  static const String emailVerifiedSuccess =
      'Email verified successfully! Welcome to Afaq Store.';
  static const String emailVerifiedSignIn =
      'Email verified successfully! Please sign in.';

  // Home
  static const String hello = 'Hello,';
  static const String searchProducts = 'Search products...';
  static const String allCategories = 'All';
  static const String popularProducts = 'Popular Products';
  static const String seeAll = 'See all';
  static const String specialOffer = 'Special Offer';

  // Categories
  static const String electronics = 'Electronics';
  static const String fashion = 'Fashion';
  static const String homeCategory = 'Home';
  static const String beauty = 'Beauty';
  static const String sports = 'Sports';

  // Product
  static const String addToCart = 'Add to Cart';
  static const String reviews = 'Reviews';
  static const String description = 'Overview';
  static const String inStock = 'In Stock';
  static const String outOfStock = 'Out of Stock';
  static const String rating = 'Rating';

  // Cart
  static const String cart = 'Cart';
  static const String emptyCart = 'Your cart is empty';
  static const String emptyCartSubtitle = 'Add items to get started';
  static const String subtotal = 'Subtotal';
  static const String shipping = 'Shipping';
  static const String shippingFree = 'Free';
  static const String total = 'Total';
  static const String proceedToCheckout = 'Checkout';
  static const String removeItem = 'Remove';

  // Wishlist
  static const String wishlist = 'Wishlist';
  static const String emptyWishlist = 'No saved items yet';
  static const String emptyWishlistSubtitle =
      'Tap the heart icon on any product to save it for later';

  // Profile
  static const String profile = 'Profile';
  static const String orderHistory = 'Order History';
  static const String shippingAddresses = 'Shipping Addresses';
  static const String paymentMethods = 'Payment Methods';
  static const String darkMode = 'Dark Mode';
  static const String privacyPolicy = 'Privacy Policy';
  static const String aboutUs = 'About Us';
  static const String contactUs = 'Contact Us';
  static const String manageProducts = 'Product Management';

  // Manage Products
  static const String addProduct = 'Add Product';
  static const String deleteProduct = 'Delete';
  static const String productTitle = 'Product Title';
  static const String productPrice = 'Price';
  static const String productCategory = 'Category';
  static const String productBrand = 'Brand';
  static const String productDescription = 'Description';
  static const String save = 'Save';

  // Errors
  static const String errorOccurred = 'Something went wrong';
  static const String noInternetConnection = 'No internet connection';
  static const String retry = 'Retry';
  static const String fieldRequired = 'This field is required';
  static const String invalidEmail = 'Please enter a valid email address';
  static const String passwordTooShort =
      'Password must be at least 6 characters';
  static const String passwordMismatch = 'Passwords do not match';

  // SharedPrefs Keys
  static const String prefOnboardingSeen = 'onboarding_seen';
  static const String prefUserLoggedIn = 'user_logged_in';
  static const String prefThemeMode = 'theme_mode';
}

class Urls{
  static const _baseUrl = String.fromEnvironment(
    'MEDBLOCKS_API_URL',
    defaultValue: 'https://medblocks.appsowk.org/api',
  );

  static const verifyMedicine = '$_baseUrl/medicine/verify';
  static String searchProducts(String query) =>
      Uri.parse('$_baseUrl/products/search').replace(queryParameters: {'q': query}).toString();

  static const reportMedicine = '$_baseUrl/medicine/report';
  static const submitProductReport = '$_baseUrl/medicine/submit-report';

  static const sendOtp = '$_baseUrl/auth/code';
  static const verifyOtp = '$_baseUrl/auth/verify';

  static String media(String? path) {
    if (path == null || path.isEmpty) return '';
    return Uri.parse(_baseUrl).resolve(path).toString();
  }

  static String readProfile = "$_baseUrl/ReadProfile";
  static String logout = "$_baseUrl/logout";
  static String completeProfile = "$_baseUrl/CreateProfile";
  static String homeBanner = "$_baseUrl/ListProductSlider";
  static String category = "$_baseUrl/CategoryList";
  static String popularProductList = "$_baseUrl/ListProductByRemark/popular";
  static String newProductList = "$_baseUrl/ListProductByRemark/new";
  static String specialProductList = "$_baseUrl/ListProductByRemark/special";
  static String productByCategory(int categoryId) => "$_baseUrl/ListProductByCategory/$categoryId";
  static String productByBrand(int brandId) => "$_baseUrl/ListProductByBrand/$brandId";
  static String productDetails(int productId) => "$_baseUrl/ProductDetailsById/$productId";
  static String addToCartList = "$_baseUrl/CreateCartList";
  static String cartList = "$_baseUrl/CartList";
  static String brandList = "$_baseUrl/BrandList";
  static String createInvoice = "$_baseUrl/InvoiceCreate";
  static String wishList = "$_baseUrl/ProductWishList";
  static String createReview = "$_baseUrl/CreateProductReview";
  static String removeWishList(int productId) => "$_baseUrl/RemoveWishList/$productId";
  static String addToWishList(int productId) => "$_baseUrl/CreateWishList/$productId";
  static String deleteCartItem(int productId) => "$_baseUrl/DeleteCartList/$productId";
  static String reviewList(int productId) => "$_baseUrl/ListReviewByProduct/$productId";
}
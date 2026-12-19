class Endpoints {
  static const String baseUrl = "https://ebook-ticket-generally-copyrighted.trycloudflare.com/api";

  // Auth
  static const String registerOwner = "/auth/register-owner";
  static const String login = "/auth/login";
  static const String getMe = "/auth/me";

  // School
  static const String registerSchool = "/auth/register-school";

  // Features
  static const String academicYears = "/academic-years";
  static const String students = "/students";

  static String get getStaffs => "/employees";

  static String get createStaff => "/employees";
  static String get departments => "/masters/departments";
  static String get designations => "/masters/designations";
  static String get roles => "/masters/roles";
  static const String holidays = "/holidays";
  static const String standards = "/standards";
  static const String subjects = "/subjects";

  // Meetly / Hangouts API v1 (relative to <API_HOST>/api/v1)
  static const String requestOtp = "/auth/request-otp";
  static const String verifyOtp = "/auth/verify-otp";
  static const String authLogin = "/auth/login";
  static const String refreshToken = "/auth/refresh-token";
  static const String profileMe = "/profiles/me";
  static const String photoPresignedUrl = "/profiles/photos/presigned-url";
  static const String profileLocation = "/profiles/location";

  // Step 3: Interests & Hobbies
  static const String interestsCatalog = "/interests/catalog";
  static const String myInterests = "/users/me/interests";
  static const String myInterestsVisibility = "/users/me/interests/visibility";
  static const String interestSuggestions = "/interests/suggestions";
}
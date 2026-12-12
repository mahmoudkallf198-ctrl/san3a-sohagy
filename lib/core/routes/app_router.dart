import 'package:flutter/material.dart';

import '../../data/models/app_user.dart';
import '../../data/models/booking.dart';
import '../../data/models/category_selection.dart';
import '../../data/models/chat_models.dart';
import '../../data/models/service_item.dart';
import '../../data/models/technician.dart';
import '../../data/repositories/home_repository.dart';
import '../../data/repositories/notifications_repository.dart';
import '../../features/account/addresses_screen.dart';
import '../../features/account/edit_profile_screen.dart';
import '../../features/account/profile_screen.dart';
import '../../features/account/saved_providers_screen.dart';
import '../../features/account/settings_screen.dart';
import '../../features/ai/ai_diagnosis_screen.dart';
import '../../features/auth/forgot_password_screen.dart';
import '../../features/auth/login_screen.dart';
import '../../features/auth/otp_verification_screen.dart';
import '../../features/auth/register_screen.dart';
import '../../features/auth/role_selection_screen.dart';
import '../../features/auth/welcome_auth_screen.dart';
import '../../features/bookings/booking_confirmed_screen.dart';
import '../../features/bookings/create_request_screen.dart';
import '../../features/bookings/set_budget_screen.dart';
import '../../features/categories/categories_screen.dart';
import '../../features/categories/category_technicians_screen.dart';
import '../../features/chat/chat_room_screen.dart';
import '../../features/details/booking_details_screen.dart';
import '../../features/details/inspection_report_screen.dart';
import '../../features/details/invoice_summary_screen.dart';
import '../../features/details/reviews_screen.dart';
import '../../features/details/service_details_screen.dart';
import '../../features/details/technician_details_screen.dart';
import '../../features/location/my_location_screen.dart';
import '../../features/location/select_location_screen.dart';
import '../../features/notifications/notifications_screen.dart';
import '../../features/onboarding/app_language_screen.dart';
import '../../features/onboarding/onboarding_screen.dart';
import '../../features/provider/active_job_screen.dart';
import '../../features/provider/all_requests_screen.dart';
import '../../features/provider/job_arrived_screen.dart';
import '../../features/provider/job_in_progress_screen.dart';
import '../../features/provider/navigation_screen.dart';
import '../../features/provider/provider_shell.dart';
import '../../features/provider/review_request_screen.dart';
import '../../features/provider/security_id_status_screen.dart';
import '../../features/provider/select_verified_jobs_screen.dart';
import '../../features/provider/update_document_screen.dart';
import '../../features/provider_onboarding/choose_craft_screen.dart';
import '../../features/provider_onboarding/face_verification_screen.dart';
import '../../features/provider_onboarding/identity_verification_screen.dart';
import '../../features/provider_onboarding/work_area_screen.dart';
import '../../features/search/search_screen.dart';
import '../../features/shell/main_shell.dart';
import '../../features/splash/splash_screen.dart';
import '../../features/support/email_us_screen.dart';
import '../../features/support/help_support_screen.dart';
import '../../features/support/support_chat_screen.dart';
import '../../features/support/usage_guide_screen.dart';
import 'app_routes.dart';

/// Unified central router connecting every screen across SAN3A.
abstract final class AppRouter {
  static final HomeRepository _homeRepository = ApiHomeRepository.instance;
  static final NotificationsRepository _notificationsRepository =
      ApiNotificationsRepository.instance;

  static Route<dynamic> onGenerateRoute(
    RouteSettings settings, {
    HomeRepository? homeRepository,
    NotificationsRepository? notificationsRepository,
  }) {
    final HomeRepository homeRepo = homeRepository ?? _homeRepository;
    final NotificationsRepository notifRepo =
        notificationsRepository ?? _notificationsRepository;
    final Object? args = settings.arguments;

    switch (settings.name) {
      case AppRoutes.splash:
        return _fade(const SplashScreen(), settings);
      case AppRoutes.appLanguage:
        return _fade(const AppLanguageScreen(), settings);
      case AppRoutes.onboarding:
        return _fade(const OnboardingScreen(), settings);
      case AppRoutes.roleSelection:
        return _slide(const RoleSelectionScreen(), settings);
      case AppRoutes.welcomeAuth:
        return _slide(
          WelcomeAuthScreen(
            role: args is UserRole ? args : UserRole.customer,
          ),
          settings,
        );
      case AppRoutes.login:
        return _fade(
          LoginScreen(
            role: args is UserRole ? args : UserRole.customer,
          ),
          settings,
        );
      case AppRoutes.register:
        return _slide(
          RegisterScreen(
            role: args is UserRole ? args : UserRole.customer,
          ),
          settings,
        );
      case AppRoutes.forgotPassword:
        return _slide(const ForgotPasswordScreen(), settings);
      case AppRoutes.otpVerification:
        String contact = '+20 10 1234 5678';
        UserRole role = UserRole.customer;
        bool isReset = false;
        String? otpChannel;
        String? displayContact;
        if (args is Map<String, Object?>) {
          if (args['contact'] is String) contact = args['contact']! as String;
          if (args['role'] is UserRole) role = args['role']! as UserRole;
          if (args['isReset'] is bool) isReset = args['isReset']! as bool;
          if (args['otpChannel'] is String) {
            otpChannel = args['otpChannel']! as String;
          }
          if (args['displayContact'] is String) {
            displayContact = args['displayContact']! as String;
          }
        }
        return _slide(
          OtpVerificationScreen(
            contact: contact,
            role: role,
            isReset: isReset,
            otpChannel: otpChannel,
            displayContact: displayContact,
          ),
          settings,
        );
      case AppRoutes.chooseCraft:
        return _slide(const ChooseCraftScreen(), settings);
      case AppRoutes.workArea:
        return _slide(
          WorkAreaScreen(isFromProfile: args == true),
          settings,
        );
      case AppRoutes.identityVerification:
        return _slide(const IdentityVerificationScreen(), settings);
      case AppRoutes.faceVerification:
        return _slide(const FaceVerificationScreen(), settings);
      case AppRoutes.providerHome:
        return _fade(
          ProviderShell(initialIndex: args is int ? args : 0),
          settings,
        );
      case AppRoutes.allRequests:
        return _slide(const AllRequestsScreen(), settings);
      case AppRoutes.reviewRequest:
        return _slide(
          ReviewRequestScreen(
            requestData: args is Map<String, dynamic> ? args : null,
          ),
          settings,
        );
      case AppRoutes.activeJob:
        return _slide(
          ActiveJobScreen(
            jobData: args is Map<String, dynamic> ? args : null,
          ),
          settings,
        );
      case AppRoutes.providerNavigation:
        return _slide(
          NavigationScreen(
            jobData: args is Map<String, dynamic> ? args : null,
          ),
          settings,
        );
      case AppRoutes.jobArrived:
        return _slide(
          JobArrivedScreen(
            jobData: args is Map<String, dynamic> ? args : null,
          ),
          settings,
        );
      case AppRoutes.jobInProgress:
        return _slide(
          JobInProgressScreen(
            jobData: args is Map<String, dynamic> ? args : null,
          ),
          settings,
        );
      case AppRoutes.selectVerifiedJobs:
        return _slide(const SelectVerifiedJobsScreen(), settings);
      case AppRoutes.securityIdStatus:
        return _slide(const SecurityIdStatusScreen(), settings);
      case AppRoutes.updateDocument:
        return _slide(const UpdateDocumentScreen(), settings);
      case AppRoutes.home:
        return _fade(
          MainShell(
            homeRepository: homeRepo,
            initialIndex: args is int ? args : 0,
          ),
          settings,
        );
      case AppRoutes.search:
        return _slide(SearchScreen(repository: homeRepo), settings);
      case AppRoutes.notifications:
        return _slide(NotificationsScreen(repository: notifRepo), settings);
      case AppRoutes.categories:
        return MaterialPageRoute<CategorySelection>(
          settings: settings,
          builder: (_) => CategoriesScreen(
            repository: homeRepo,
            selectedCategoryId: args is String ? args : null,
          ),
        );
      case AppRoutes.categoryTechnicians:
        return _slide(
          CategoryTechniciansScreen(
            categoryId: args is String ? args : 'plumbing',
          ),
          settings,
        );
      case AppRoutes.myLocation:
        return _slide(
          MyLocationScreen(
            initialLocation:
                args is String ? args : 'El-Mahmoudeya, Beheira',
          ),
          settings,
        );
      case AppRoutes.selectLocation:
        return _slide(
          SelectLocationScreen(
            initialLocation:
                args is String ? args : 'El-Mahmoudeya, Beheira',
          ),
          settings,
        );
      case AppRoutes.technicianDetails:
        if (args is Technician) {
          return _slide(TechnicianDetailsScreen(technician: args), settings);
        }
        if (args is Map<String, Object?> && args['technician'] is Technician) {
          return _slide(
            TechnicianDetailsScreen(
              technician: args['technician']! as Technician,
              categoryThemeId: args['categoryTheme'] as String?,
            ),
            settings,
          );
        }
        return _unavailable(settings, 'Technician');
      case AppRoutes.reviews:
        return _slide(
          ReviewsScreen(technician: args is Technician ? args : null),
          settings,
        );
      case AppRoutes.serviceDetails:
        if (args is HomeService) {
          return _slide(ServiceDetailsScreen(service: args), settings);
        }
        return _unavailable(settings, 'Service');
      case AppRoutes.createRequest:
        HomeService? initialService;
        String? initialProvider;
        Technician? initialTechnician;
        int initialFee = 250;
        if (args is HomeService) {
          initialService = args;
        } else if (args is Map<String, Object?>) {
          final Object? s = args['service'];
          final Object? p = args['provider'];
          final Object? t = args['technician'];
          final Object? f = args['fee'];
          if (s is HomeService) initialService = s;
          if (p is String) initialProvider = p;
          if (t is Technician) initialTechnician = t;
          if (f is int) initialFee = f;
        }
        return _slide(
          CreateRequestScreen(
            initialService: initialService,
            initialProvider: initialProvider,
            initialTechnician: initialTechnician,
            initialFee: initialFee,
          ),
          settings,
        );
      case AppRoutes.aiDiagnosis:
        final String? initialProblem = args is String ? args : null;
        return _slide(
          AiDiagnosisScreen(initialProblem: initialProblem),
          settings,
        );
      case AppRoutes.setBudget:
        String serviceName = 'Electrical Repair';
        int budget = 250;
        int? seId;
        String? serviceType;
        if (args is Map<String, Object?>) {
          if (args['serviceName'] is String) {
            serviceName = args['serviceName']! as String;
          }
          if (args['budget'] is int) budget = args['budget']! as int;
          if (args['seId'] is int) seId = args['seId']! as int;
          if (args['serviceType'] is String) {
            serviceType = args['serviceType']! as String;
          }
        }
        return _slide(
          SetBudgetScreen(
            serviceName: serviceName,
            initialBudget: budget,
            seId: seId,
            serviceType: serviceType,
          ),
          settings,
        );
      case AppRoutes.bookingConfirmed:
        return _slide(
          BookingConfirmedScreen(
            providerName: args is String ? args : 'Mahmoud',
          ),
          settings,
        );
      case AppRoutes.invoiceSummary:
        String client = 'Youssef Mahmoud';
        String service = 'Electrical Repair';
        String basePrice = '250 EGP';
        String extraPrice = '0 EGP';
        String total = '250 EGP';
        String timeTaken = '1h 24m';
        int? boId;
        bool showBackToHome = false;
        if (args is Map<String, Object?>) {
          if (args['client'] is String) client = args['client']! as String;
          if (args['service'] is String) service = args['service']! as String;
          if (args['price'] is String) total = args['price']! as String;
          if (args['basePrice'] is String) {
            basePrice = args['basePrice']! as String;
          } else {
            basePrice = total;
          }
          if (args['extraPrice'] is String) {
            extraPrice = args['extraPrice']! as String;
          }
          if (args['timeTaken'] is String) {
            timeTaken = args['timeTaken']! as String;
          }
          if (args['boId'] is int) boId = args['boId']! as int;
          if (args['showBackToHome'] is bool) {
            showBackToHome = args['showBackToHome']! as bool;
          }
        }
        return _slide(
          InvoiceSummaryScreen(
            clientName: client,
            serviceName: service,
            timeTaken: timeTaken,
            basePrice: basePrice,
            extraPrice: extraPrice,
            totalAmount: total,
            boId: boId,
            showBackToHome: showBackToHome,
          ),
          settings,
        );
      case AppRoutes.bookingDetails:
        if (args is Booking) {
          return _slide(BookingDetailsScreen(booking: args), settings);
        }
        return _unavailable(settings, 'Booking');
      case AppRoutes.inspectionReport:
        if (args is Booking) {
          return MaterialPageRoute<QuoteDecision>(
            settings: settings,
            builder: (_) => InspectionReportScreen(booking: args),
          );
        }
        return MaterialPageRoute<QuoteDecision>(
          settings: settings,
          builder: (_) => const _UnavailableScreen(label: 'Inspection Report'),
        );
      case AppRoutes.chatRoom:
        if (args is ChatThread) {
          return _slide(ChatRoomScreen(thread: args), settings);
        }
        if (args is Map<String, Object?> && args['thread'] is ChatThread) {
          return _slide(
            ChatRoomScreen(
              thread: args['thread']! as ChatThread,
              isProviderMode: args['isProvider'] == true,
            ),
            settings,
          );
        }
        return _unavailable(settings, 'Conversation');
      case AppRoutes.profile:
        return _slide(const ProfileScreen(), settings);
      case AppRoutes.editProfile:
        return _slide(const EditProfileScreen(), settings);
      case AppRoutes.settings:
        return _slide(const SettingsScreen(), settings);
      case AppRoutes.savedProviders:
        return _slide(
          SavedProvidersScreen(homeRepository: homeRepo),
          settings,
        );
      case AppRoutes.addresses:
        return _slide(const AddressesScreen(), settings);
      case AppRoutes.helpSupport:
        return _slide(const HelpSupportScreen(), settings);
      case AppRoutes.usageGuide:
        return _slide(const UsageGuideScreen(), settings);
      case AppRoutes.supportChat:
        return _slide(const SupportChatScreen(), settings);
      case AppRoutes.emailUs:
        return _slide(const EmailUsScreen(), settings);
      default:
        return _fade(const SplashScreen(), settings);
    }
  }

  static Route<dynamic> _unavailable(RouteSettings settings, String label) {
    return _fade(_UnavailableScreen(label: label), settings);
  }

  static PageRouteBuilder<dynamic> _fade(Widget page, RouteSettings settings) {
    return PageRouteBuilder<dynamic>(
      settings: settings,
      transitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (_, __, ___) => page,
      transitionsBuilder: (_, Animation<double> animation, __, Widget child) =>
          FadeTransition(opacity: animation, child: child),
    );
  }

  static PageRouteBuilder<dynamic> _slide(Widget page, RouteSettings settings) {
    return PageRouteBuilder<dynamic>(
      settings: settings,
      transitionDuration: const Duration(milliseconds: 280),
      pageBuilder: (_, __, ___) => page,
      transitionsBuilder: (_, Animation<double> animation, __, Widget child) {
        final Animation<Offset> offset = Tween<Offset>(
          begin: const Offset(1, 0),
          end: Offset.zero,
        ).animate(
          CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
        );
        return SlideTransition(position: offset, child: child);
      },
    );
  }
}

class _UnavailableScreen extends StatelessWidget {
  const _UnavailableScreen({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(label)),
      body: Center(
        child: Text('$label unavailable. Go back and select an item.'),
      ),
    );
  }
}

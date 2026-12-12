import '../../state/account_controller.dart';

/// Centralized English-to-Arabic translations for SAN3A.
///
/// Arabic strings for PDF frames (`Frame 39`–`Frame 55`) are taken verbatim
/// from the design PDFs. Screens without PDFs follow the same terminology.
abstract final class AppL10n {
  static bool get isAr =>
      AccountController.instance.locale.languageCode == 'ar';

  static String pick(String en, String ar) => isAr ? ar : en;

  /// Translates [en] to Arabic when the active locale is `ar`.
  /// Falls back to [en] if no translation entry exists.
  static String tr(String en) {
    if (!isAr) return en;
    return _enToAr[en] ?? en;
  }

  /// Helper for common dynamic patterns.
  static String welcomeUser(String firstName) =>
      isAr ? 'أهلاً وسهلاً، $firstName 👋' : 'Welcome back, $firstName 👋';

  static String greetingUser(String firstName) =>
      isAr ? 'أهلاً، $firstName 👋' : 'Hello, $firstName 👋';

  static String reviewsCount(int count) =>
      isAr ? '($count تقييمًا)' : '($count reviews)';

  static String yearsExp(int years) =>
      isAr ? 'خبرة $years سنوات' : '$years yrs exp';

  static String minutesAway(int mins) =>
      isAr ? 'يبعد $mins دقيقة' : '$mins mins away';

  static String egpAmount(num amount) {
    final String numStr =
        amount % 1 == 0 ? amount.toInt().toString() : amount.toString();
    return isAr ? '$numStr ج.م' : '$numStr EGP';
  }

  static String stepOf(int current, int total) =>
      isAr ? 'الخطوة $current من $total' : 'Step $current of $total';

  static const Map<String, String> _enToAr = <String, String>{
    // ── PDF-verified Splash & Onboarding (Frames 51, 50, 49) ────────────────
    'SAN3A': 'SAN3A',
    'Home Services': 'خدمات منزلية',
    'Welcome to SAN3A': 'أهلا بكم في SAN3A',
    'Top professionals at your service.\nFast, safe, and reliable.':
        'أفضل المحترفين في خدمتكم\nسريع وآمن وموثوق',
    'Top Quality Service': 'خدمة عالية الجودة',
    'All our craftsmen are top-rated and verified for your safety.':
        'جميع حرفيينا يتمتعون بسمعة ممتازة وتم التحقق من ذلك لضمان سلامتك',
    'Easy Booking': 'حجز سهل',
    'Book a service in just a few taps and get it done right away.':
        'اطلب الخدمة ببضع نقرات فقط وأنجز ذلك على الفور',
    'Next': 'التالي',
    'Skip': 'يتخطى',
    'Get Started': 'ابدأ الآن',

    // ── PDF-verified Auth (Frames 48, 47, 46, 55) ───────────────────────────
    "Let's Get Started!": 'هيا نبدأ!',
    'Log in to access your account or create a new one to join us.':
        'قم بتسجيل الدخول للوصول إلى حسابك أو أنشئ حسابًا جديدًا للانضمام إلينا.',
    'Log In': 'تسجيل الدخول',
    'Sign Up': 'إنشاء حساب',
    'Welcome back to SAN3A': 'أهلا بكم مجدداً في SAN3A',
    'Phone Number or Email': 'رقم الهاتف أو البريد الإلكتروني',
    'Enter your phone or email': 'أدخل رقم هاتفك أو بريدك الإلكتروني',
    'Password': 'كلمة المرور',
    'Enter your password': 'أدخل كلمة المرور الخاصة بك',
    'Forgot Password?': 'هل نسيت كلمة السر؟',
    "Don't have an account?": 'ليس لديك حساب؟',
    'Create a new account': 'إنشاء حساب جديد',
    'Create Account': 'إنشاء حساب',
    'Create your SAN3A account': 'أنشئ حسابك على SAN3A',
    'Full Name': 'الاسم الكامل',
    'Enter your full name': 'أدخل اسمك الكامل',
    'Phone Number': 'رقم التليفون',
    'Enter your phone number': 'أدخل رقم هاتفك',
    'Email': 'بريد إلكتروني',
    'Enter your email': 'أدخل بريدك الإلكتروني',
    'Create a password': 'أنشئ كلمة مرور',
    'Confirm Password': 'تأكيد كلمة المرور',
    'Re-enter your password': 'تأكيد كلمة المرور',
    'Already have an account?': 'هل لديك حساب بالفعل؟',
    'Log in here': 'سجل دخولك هنا',

    // ── PDF-verified Home & Shell (Frame 45) ────────────────────────────────
    'YOUR LOCATION': 'موقعك',
    'Aswan Sports Stadium': 'أستاد اسوان الرياضي',
    'What service do you need today?': 'ما الخدمة التي تحتاجها اليوم؟',
    'Search for plumber, electrician...': 'ابحث عن سباك، كهربائي...',
    'Categories': 'فئات',
    'See All': 'عرض الكل',
    'Plumbing': 'أعمال السباكة',
    'Electrician': 'كهربائي',
    'Electrical': 'كهربائي',
    'Carpentry': 'نجارة',
    'Painting': 'تلوين',
    'AC Repair': 'إصلاح مكيفات الهواء',
    'Cleaning': 'تنظيف',
    'Top Rated': 'الأعلى تقييمًا',
    'Book Now': 'اطلب الان',
    'Home': 'بيت',
    'Orders': 'طلبات',
    'Inbox': 'صندوق الوارد',
    'Account': 'حساب',

    // ── PDF-verified Technician Profile (Frame 44) ──────────────────────────
    'Profile': 'حساب تعريفي',
    'Chat': 'محادثة',
    'Call': 'يتصل',
    'About': 'عن',
    'Specializing in home electrical systems, maintenance, and appliance repair.':
        'متخصصون في شبكات الكهرباء المنزلية، الصيانة وإصلاح الأجهزة.',
    'Portfolio': 'مَلَفّ',
    'Reviews': 'التقييمات',
    'Excellent work and very punctual.': 'عمل ممتاز والتزام بالمواعيد.',

    // ── PDF-verified Booking Details & Confirmed (Frames 43, 42) ────────────
    'Booking Details': 'تفاصيل الحجز',
    'Service Location': 'موقع الخدمة',
    'Al-Mahmoudiya, Aswan': 'أمس في المحمودية',
    'Change': 'يتغير',
    'Select Date': 'حدد التاريخ',
    'Select Time': 'حدد الوقت',
    'Today': 'اليوم',
    'Tomorrow': 'غداً',
    'Problem Description': 'وصف المشكلة',
    'Describe your issue here...': 'اكتب التفاصيل هنا...',
    'Confirm Request': 'تأكيد الطلب',
    'Inspection Fee': 'رسوم الفحص',
    '250 EGP': '٢٥٠ ج.م',
    'Booking Confirmed!': 'تم تأكيد الحجز!',
    'Mahmoud is on the way to your location.':
        'محمود في طريقه إلى موقعك.',
    'Track Order': 'تتبع الطلب',
    'Back to Home': 'العودة إلى الصفحة الرئيسية',

    // ── PDF-verified My Orders (Frame 41) ───────────────────────────────────
    'My Orders': 'طلباتي',
    'Upcoming': 'قريباً',
    'Completed': 'مكتمل',
    'Pending': 'قيد الانتظار',
    'View Details': 'عرض التفاصيل',

    // ── PDF-verified Inbox (Frame 40) ───────────────────────────────────────
    'Search messages...': 'ابحث عن الرسائل...',
    'I will arrive in 10 minutes.': 'سأصل خلال 10 دقائق.',

    // ── PDF-verified My Profile (Frame 39) ──────────────────────────────────
    'My Profile': 'ملفي الشخصي',
    'Account Settings': 'إعدادات الحساب',
    'Personal Information': 'معلومات شخصية',
    'Saved Addresses': 'العناوين المحفوظة',
    'General': 'عام',
    'Help & Support': 'المساعدة والدعم',
    'Log Out': 'تسجيل الخروج',
    'Log out': 'تسجيل الخروج',

    // ── Remaining Auth Screens (no PDF) ─────────────────────────────────────
    'Choose Your Role': 'اختر دورك',
    'How would you like to use SAN3A?': 'كيف تود استخدام SAN3A؟',
    'Customer': 'عميل',
    'I need home services and trusted craftsmen':
        'أحتاج إلى خدمات منزلية وحرفيين موثوقين',
    'Craftsman / Service Provider': 'حرفي / مقدم خدمة',
    'I offer home maintenance & repair services':
        'أقدم خدمات الصيانة والإصلاح المنزلي',
    'Continue': 'متابعة',
    'Forgot Password': 'نسيت كلمة السر',
    'Enter your phone number or email to receive a verification code.':
        'أدخل رقم هاتفك أو بريدك الإلكتروني لاستلام رمز التحقق.',
    'Send Code': 'إرسال الرمز',
    'OTP Verification': 'التحقق من الرمز',
    'Enter the 4-digit code sent to': 'أدخل الرمز المكون من 4 أرقام المرسل إلى',
    'Verify': 'تحقق',
    'Resend Code': 'إعادة إرسال الرمز',
    "Didn't receive the code?": 'لم يصلك الرمز؟',
    'Terms & Conditions': 'الشروط والأحكام',
    'I agree to the Terms of Service and Privacy Policy':
        'أوافق على شروط الخدمة وسياسة الخصوصية',
    'This field is required': 'هذا الحقل مطلوب',
    'Passwords do not match': 'كلمتا المرور غير متطابقتين',
    'Password must be at least 8 characters':
        'يجب أن تكون كلمة المرور 8 أحرف على الأقل',
    'Enter a valid email address': 'أدخل بريداً إلكترونياً صحيحاً',
    'Enter a valid Egyptian mobile number (11 digits)':
        'أدخل رقم هاتف مصري صحيح (11 رقماً)',

    // ── Remaining Location, Categories, Search, Notifications (no PDF) ──────
    'My Location': 'موقعي',
    'Select Location': 'تحديد الموقع',
    'Current Location': 'الموقع الحالي',
    'Confirm Location': 'تأكيد الموقع',
    'Search for a street, district...': 'ابحث عن شارع أو حي...',
    'Use Current Location': 'استخدام موقعي الحالي',
    'All Service': 'جميع الخدمات',
    'All Services': 'جميع الخدمات',
    'Search': 'بحث',
    'Search services or craftsmen...': 'ابحث عن خدمات أو حرفيين...',
    'Recent Searches': 'عمليات البحث الأخيرة',
    'Clear': 'مسح',
    'No results found': 'لم يتم العثور على نتائج',
    'Notifications': 'الإشعارات',
    'Mark all as read': 'تحديد الكل كمقروء',
    'No notifications yet': 'لا توجد إشعارات بعد',

    // ── Remaining Details, Reviews, Budget, Invoice (no PDF) ────────────────
    'All Reviews': 'جميع التقييمات',
    'Set Budget': 'تحديد الميزانية',
    'Enter your estimated budget': 'أدخل ميزانيتك التقديرية',
    'Suggested Range': 'النطاق المقترح',
    'Confirm Budget': 'تأكيد الميزانية',
    'Invoice Summary': 'ملخص الفاتورة',
    'Service Fee': 'رسوم الخدمة',
    'Materials': 'الخامات',
    'Total': 'الإجمالي',
    'Pay Now': 'ادفع الآن',
    'Download Receipt': 'تحميل الإيصال',
    'Inspection Report': 'تقرير الفحص',
    'Service Details': 'تفاصيل الخدمة',
    'Active': 'نشط',
    'Cancelled': 'ملغي',
    'Rate Service': 'تقييم الخدمة',
    'Cancel Order': 'إلغاء الطلب',
    'Rebook': 'إعادة الحجز',

    // ── Remaining Chat & Call (no PDF) ──────────────────────────────────────
    'Type a message...': 'اكتب رسالة...',
    'Voice Call': 'مكالمة صوتية',
    'Calling...': 'جارٍ الاتصال...',
    'Connected': 'متصل',
    'Mute': 'كتم الصوت',
    'Speaker': 'مكبر الصوت',
    'End Call': 'إنهاء المكالمة',
    'Online': 'متصل الآن',

    // ── Remaining Account, Settings, Support (no PDF) ───────────────────────
    'Edit Profile': 'تعديل الملف الشخصي',
    'First Name': 'الاسم الأول',
    'Last Name': 'اسم العائلة',
    'Save Changes': 'حفظ التغييرات',
    'Profile updated': 'تم تحديث الملف الشخصي',
    'Add New Address': 'إضافة عنوان جديد',
    'Address Label': 'تسمية العنوان',
    'Address Details': 'تفاصيل العنوان',
    'Save Address': 'حفظ العنوان',
    'Saved Providers': 'الحرفيون المحفوظون',
    'No saved providers yet': 'لا يوجد حرفيون محفوظون بعد',
    'App Language': 'لغة التطبيق',
    'Settings': 'الإعدادات',
    'Dark Mode': 'الوضع الداكن',
    'Push Notifications': 'الإشعارات الفورية',
    'Booking Updates': 'تحديثات الطلبات',
    'Usage Guide': 'دليل الاستخدام',
    'Support Chat': 'محادثة الدعم',
    'Email Us': 'راسلنا عبر البريد',
    'How can we help you?': 'كيف يمكننا مساعدتك؟',
    'Frequently Asked Questions': 'الأسئلة الشائعة',
    'Send Email': 'إرسال بريد إلكتروني',
    'Subject': 'الموضوع',
    'Message': 'الرسالة',
    'Send': 'إرسال',

    // ── Craftsman Onboarding (no PDF) ───────────────────────────────────────
    'Choose Your Craft': 'اختر حرفتك',
    'Select the primary service you specialize in':
        'اختر الخدمة الأساسية التي تتخصص فيها',
    'Work Area': 'نطاق العمل',
    'Select the districts where you can accept orders':
        'اختر المناطق التي يمكنك استقبال الطلبات فيها',
    'Service Radius': 'نطاق الخدمة',
    'Identity Verification': 'التحقق من الهوية',
    'Upload your National ID (Front & Back)':
        'ارفع صورة بطاقة الرقم القومي (الأمام والخلف)',
    'National ID Front': 'الوجه الأمامي للبطاقة',
    'National ID Back': 'الوجه الخلفي للبطاقة',
    'Face Verification': 'التحقق من الوجه',
    'Take a clear selfie to verify your identity':
        'التقط صورة سيلفي واضحة للتحقق من هويتك',
    'Capture Photo': 'التقاط صورة',
    'Submit for Review': 'إرسال للمراجعة',

    // ── Provider Flow (no PDF) ──────────────────────────────────────────────
    'Dashboard': 'لوحة التحكم',
    'Requests': 'الطلبات',
    'Wallet': 'المحفظة',
    'Online for Orders': 'متاح لاستقبال الطلبات',
    'Offline': 'غير متاح',
    "Today's Earnings": 'أرباح اليوم',
    'Completed Jobs': 'الطلبات المكتملة',
    'Rating': 'التقييم',
    'New Requests': 'طلبات جديدة',
    'All Requests': 'جميع الطلبات',
    'Review Request': 'مراجعة الطلب',
    'Accept': 'قبول',
    'Decline': 'رفض',
    'Active Job': 'الطلب النشط',
    'Navigate to Customer': 'التوجه إلى العميل',
    'Navigation': 'الملاحة',
    'I Have Arrived': 'لقد وصلت',
    'Job Arrived': 'تم الوصول للموقع',
    'Start Job': 'بدء العمل',
    'Job In Progress': 'العمل قيد التنفيذ',
    'Complete Job': 'إنهاء العمل',
    'Available Balance': 'الرصيد المتاح',
    'Withdraw': 'سحب الرصيد',
    'Recent Transactions': 'أحدث المعاملات',
    'Select Verified Jobs': 'تحديد المهن الموثقة',
    'Security & ID Status': 'حالة الأمان والهوية',
    'Verified': 'موثّق',
    'Update Document': 'تحديث المستند',
    'Switch to Customer Mode': 'التبديل إلى وضع العميل',
    'Switch to Provider Mode': 'التبديل إلى وضع الحرفي',

    // ── Categories, Professions, Locations & Mock Data ──────────────────────
    'All': 'الكل',
    'Plumber': 'سباك',
    'Plumbers': 'السباكون',
    'Electricians': 'الكهربائيون',
    'Carpenters': 'النجارون',
    'Painters': 'الدهانون',
    'AC Technicians': 'فنيو التكييف',
    'Cleaners': 'عمال النظافة',
    'Cleaner': 'عامل نظافة',
    'Electrical Repair': 'إصلاح كهرباء',
    'Leak & Pipe Repair': 'إصلاح تسريب ومواسير',
    'Ceiling Fan & Lighting Setup': 'تركيب مروحة وإضاءة',
    'Furniture & Door Carpentry': 'نجارة أثاث وأبواب',
    'Interior Room Painting': 'دهان ونقاشة داخلية',
    'AC Maintenance & Repair': 'صيانة وإصلاح التكييف',
    'Deep Home Cleaning': 'تنظيف منزلي عميق',
    'Plumbing Maintenance': 'صيانة سباكة',
    'AC Filter Cleaning': 'تنظيف فلتر المكيف',
    'Ceiling Fan Installation': 'تركيب مروحة سقف',
    'El-Mahmoudeya, Beheira': 'المحمودية، البحيرة',
    'Beheira، El-Mahmoudeya': 'البحيرة، المحمودية',
    'Beheira، Damanhour': 'البحيرة، دمنهور',
    'Beheira': 'البحيرة',
    'El-Mahmoudeya': 'المحمودية',
    'Damanhour': 'دمنهور',
    'Itay Al Barud, Station St': 'إيتاي البارود، شارع المحطة',
    'Damanhour, Beheira': 'دمنهور، البحيرة',
    'Kafr El Dawwar': 'كفر الدوار',
    'Itay Al Barud': 'إيتاي البارود',
    'Ahmed Hassan': 'أحمد حسن',
    'Kareem Sayed': 'كريم سيد',
    'Karim Saeed': 'كريم سعيد',
    'Tarek Ziad': 'طارق زياد',
    'Omar Ali': 'عمر علي',
    'Mahmoud Ahmed': 'محمود أحمد',
    'Mona Adel': 'منى عادل',
    'Tarek Yassin': 'طارق ياسين',
    'Youssef Mahmoud': 'يوسف محمود',
    'Work': 'العمل',
    'Other': 'أخرى',
    '150 EGP': '150 ج.م',
    '200 EGP': '200 ج.م',
    '100 EGP': '100 ج.م',
    '0 EGP': '0 ج.م',
    '1h 24m': '1 س 24 د',
    '+250 EGP': '+250 ج.م',
    '+200 EGP': '+200 ج.م',
    '+150 EGP': '+150 ج.م',
    '+400 EGP': '+400 ج.م',
    '+180 EGP': '+180 ج.م',
    'Oct 1, 2026': '1 أكتوبر 2026',
    'Sep 28, 2026': '28 سبتمبر 2026',
    'Sep 15, 2026': '15 سبتمبر 2026',
    'Excellent work! Mahmoud was on time and fixed the electrical issue perfectly. Highly recommended.':
        'عمل ممتاز! كان محمود في الموعد وأصلح مشكلة الكهرباء بإتقان. أنصح به بشدة.',
    'Very professional and polite. Left the place clean after finishing the job.':
        'محترف ومهذب جداً. ترك المكان نظيفاً بعد إنهاء العمل.',
    'Good service, but arrived 15 minutes late. The work quality is solid though.':
        'خدمة جيدة، لكنه تأخر 15 دقيقة. جودة العمل ممتازة رغم ذلك.',
    'Find a Professional': 'ابحث عن محترف',
    'Browse categories or use search to find top-rated craftsmen near you.':
        'تصفح الفئات أو استخدم البحث للعثور على أفضل الحرفيين بالقرب منك.',
    'Book & Confirm': 'احجز وأكد الطلب',
    'Check reviews, pick a suitable time, and confirm your exact location.':
        'راجع التقييمات، واختر الوقت المناسب، وأكد موقعك بدقة.',
    'Easy Communication': 'تواصل سهل',
    'Use the in-app chat or call features to communicate securely with the worker.':
        'استخدم المحادثة أو الاتصال داخل التطبيق للتواصل بأمان مع الحرفي.',
    'Pay & Rate': 'ادفع وقيّم',
    "Pay securely via app or cash. Don't forget to rate your experience to help others!":
        'ادفع بأمان عبر التطبيق أو نقداً. ولا تنس تقييم تجربتك لمساعدة الآخرين!',
    'Job Payment (Youssef M.)': 'دفعة طلب (يوسف م.)',
    'Job Payment (Ahmed Ali)': 'دفعة طلب (أحمد علي)',
    'Job Payment (Sara T.)': 'دفعة طلب (سارة ط.)',
    'Job Payment (Khaled Omar)': 'دفعة طلب (خالد عمر)',
    'Job Payment (Omar Sayed)': 'دفعة طلب (عمر سيد)',
    'Electrical Repair #142': 'إصلاح كهرباء #142',
    'Completed on Oct 5, 2026 • Client: Youssef M.':
        'مكتمل في 5 أكتوبر 2026 • العميل: يوسف م.',
    'Lighting Setup #128': 'تجهيز إضاءة #128',
    'Completed on Sep 29, 2026 • Client: Ahmed K.':
        'مكتمل في 29 سبتمبر 2026 • العميل: أحمد ك.',
    'Socket Fixing #115': 'إصلاح مقبس #115',
    'Completed on Sep 20, 2026 • Client: Sara T.':
        'مكتمل في 20 سبتمبر 2026 • العميل: سارة ط.',
    'Earnings': 'الأرباح',
    'Accepted': 'مقبول',
    'In Progress': 'جاري التنفيذ',
    'Arrived': 'وصلت',
    'On the Way': 'في الطريق',
    'Service': 'الخدمة',
    'accepted': 'مقبول',
    'pending': 'قيد الانتظار',
    'in_progress': 'جاري التنفيذ',
    'completed': 'مكتمل',
    'cancelled': 'ملغي',
  };
}

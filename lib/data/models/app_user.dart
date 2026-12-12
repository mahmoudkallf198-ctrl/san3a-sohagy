/// The user roles supported in SAN3A.
enum UserRole { customer, provider, admin }

class AppUser {
  const AppUser({
    required this.id,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.role,
    this.isVerified = true,
    this.nationalId,
    this.srId,
    this.status,
    this.profileImage,
  });

  final String id;
  final String fullName;
  final String email;
  final String phone;
  final UserRole role;
  final bool isVerified;
  final String? nationalId;
  final int? srId;
  final String? status;
  final String? profileImage;

  int? get numericId => int.tryParse(id);

  factory AppUser.fromJson(Map<String, dynamic> json) {
    final String fName = (json['u_f_name'] as String? ?? '').trim();
    final String rawLName = (json['u_l_name'] as String? ?? '').trim();
    final String lName = rawLName == '-' ? '' : rawLName;
    final String combined = '$fName $lName'.trim();
    final String roleStr = (json['u_role'] as String? ?? 'customer').toLowerCase();
    final String statusStr = (json['u_status'] as String? ?? 'active').toLowerCase();

    return AppUser(
      id: (json['u_id'] ?? '').toString(),
      fullName: combined.isNotEmpty ? combined : (json['full_name'] as String? ?? ''),
      email: json['u_email'] as String? ?? '',
      phone: json['u_phone'] as String? ?? '',
      role: roleStr == 'admin'
          ? UserRole.admin
          : (roleStr == 'provider' ? UserRole.provider : UserRole.customer),
      isVerified: statusStr == 'active',
      srId: (json['sr_id'] as num?)?.toInt(),
      status: statusStr,
      profileImage: json['u_profile_image'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    final List<String> parts = fullName.trim().split(RegExp(r'\s+'));
    final String first = parts.isNotEmpty ? parts.first : '';
    final String last = parts.length > 1 ? parts.sublist(1).join(' ') : '-';
    return <String, dynamic>{
      'u_id': int.tryParse(id) ?? id,
      'u_f_name': first,
      'u_l_name': last,
      'u_email': email.isEmpty ? null : email,
      'u_phone': phone.isEmpty ? null : phone,
      'u_role': role == UserRole.admin
          ? 'admin'
          : (role == UserRole.provider ? 'provider' : 'customer'),
      'u_status': status ?? (isVerified ? 'active' : 'pending_verification'),
      'u_profile_image': profileImage,
      'sr_id': srId,
    };
  }
}

/// Returned by POST /api/v1/auth/register before OTP verification.
class RegisterResult {
  const RegisterResult({
    required this.userId,
    required this.role,
    required this.otpTarget,
    required this.resendAfterSeconds,
    this.otpChannel,
    this.otpDestination,
  });

  final int userId;
  final UserRole role;
  final String otpTarget;
  final int resendAfterSeconds;
  final String? otpChannel;
  final String? otpDestination;
}

/// Data collected by the Register form (including provider live ID verification).
class RegisterRequest {
  const RegisterRequest({
    required this.fullName,
    required this.email,
    required this.phone,
    required this.password,
    required this.role,
    this.nationalId,
    this.hasLiveVerification = false,
  });

  final String fullName;
  final String email;
  final String phone;
  final String password;
  final UserRole role;
  final String? nationalId;
  final bool hasLiveVerification;
}

import 'package:equatable/equatable.dart';

/// Foydalanuvchiga ko'rsatiladigan xatolar ierarxiyasi.
///
/// `sealed` — UI `switch` bilan to'liq ishlov bera oladi.
sealed class Failure extends Equatable {
  const Failure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

final class NotFoundFailure extends Failure {
  const NotFoundFailure([super.message = 'Ma\'lumot topilmadi.']);
}

final class UnknownFailure extends Failure {
  const UnknownFailure([super.message = 'Kutilmagan xatolik yuz berdi.']);
}

/// 401 — login/parol noto'g'ri yoki sessiya tugagan.
final class AuthFailure extends Failure {
  const AuthFailure([super.message = 'Login yoki parol noto\'g\'ri.']);
}

/// Akkaunt to'g'ri, lekin roli `courier` emas (oshxona, admin va h.k.).
final class RoleFailure extends Failure {
  const RoleFailure([super.message = 'Bu ilova faqat kuryerlar uchun.']);
}

/// 409 — holat o'tishi BR-14 ga zid (masalan, allaqachon olingan buyurtma).
final class ConflictFailure extends Failure {
  const ConflictFailure([
    super.message = 'Buyurtma holati o\'zgargan. Ro\'yxatni yangilang.',
  ]);
}

/// Skanerlangan QR token tizimda yo'q.
final class InvalidQrFailure extends Failure {
  const InvalidQrFailure([
    super.message = 'QR kod noto\'g\'ri yoki bu tizimga tegishli emas.',
  ]);
}

import 'package:flutter/material.dart';
import 'package:menu_courier_app/app/theme/app_colors.dart';
import 'package:menu_courier_app/core/utils/money.dart';
import 'package:menu_courier_app/features/orders/domain/entities/courier_order.dart';
import 'package:menu_courier_app/features/orders/domain/entities/order_enums.dart';

/// Enum'larning UI matnlari — domain'ni toza saqlash uchun shu yerda.
extension OrderStatusLabel on OrderStatus {
  String get label => switch (this) {
    OrderStatus.accepted => 'Qabul qilindi',
    OrderStatus.ready => 'Tayyor',
    OrderStatus.onTheWay => 'Yo\'lda',
    OrderStatus.delivered => 'Topshirildi',
    OrderStatus.cancelled => 'Bekor qilindi',
  };
}

extension PaymentTypeLabel on PaymentType {
  String get emoji => switch (this) {
    PaymentType.cash => '💵',
    PaymentType.cardTransfer => '💳',
    PaymentType.prepaid => '📦',
  };

  String get label => switch (this) {
    PaymentType.cash => 'Naqd',
    PaymentType.cardTransfer => 'Karta',
    PaymentType.prepaid => 'To\'langan',
  };

  Color get color => switch (this) {
    PaymentType.cash => AppColors.cash,
    PaymentType.cardTransfer => AppColors.card,
    PaymentType.prepaid => AppColors.prepaid,
  };
}

extension CourierOrderLabels on CourierOrder {
  /// Kartadagi qisqa yozuv: `💵 Naqd · 45 000 so'm`. Paketda summa ko'rsatilmaydi —
  /// kuryer pul so'rab qolmasin.
  String get paymentBadge => paymentType == PaymentType.prepaid
      ? '${paymentType.emoji} ${paymentType.label}'
      : '${paymentType.emoji} ${paymentType.label} · ${formatSum(total)}';

  /// Topshirishda kuryer nima qilishi kerak.
  String get paymentInstruction => switch (paymentType) {
    PaymentType.cash => '${formatSum(total)} naqd oling',
    PaymentType.cardTransfer => 'Mijoz chekini tekshiring',
    PaymentType.prepaid => 'Pul olinmaydi (oldindan to\'langan)',
  };

  String get itemsSummary =>
      items.map((i) => '${i.name} × ${i.qty}').join('\n');
}

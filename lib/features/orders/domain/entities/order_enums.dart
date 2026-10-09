// Kontrakt enum'lari (Draft v0). JSON qiymatlari — `data/models` da.

/// `accepted → ready → on_the_way → delivered`, yon tarmoq — `cancelled`.
enum OrderStatus { accepted, ready, onTheWay, delivered, cancelled }

enum OrderType { daily, package }

/// `prepaid` — paket kuni, pul oldindan to'langan (kuryer pul olmaydi).
enum PaymentType { cash, cardTransfer, prepaid }

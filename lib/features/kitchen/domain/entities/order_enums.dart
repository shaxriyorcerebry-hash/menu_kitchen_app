// Kontraktdagi enum'lar (Tizim kontrakti, 2-bo'lim).

enum OrderStatus { accepted, ready, onTheWay, delivered, cancelled }

/// `daily` — bir kunlik, `package` — 14 kunlik paketning bir kuni.
enum OrderType { daily, package }

enum PaymentType { cash, cardTransfer, prepaid }

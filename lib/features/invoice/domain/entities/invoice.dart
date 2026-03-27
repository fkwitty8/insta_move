class InvoiceEntity {
  final String id;          // payment hash or internal id
  final String bolt11;      // the encoded invoice string
  final int amountMsat;     // amount in millisatoshis
  final String description; // memo
  final DateTime createdAt;
  final DateTime? expiresAt;
  final bool isPaid;
  final String? preimage;
  final String? paymentHash;
  final String? paymentRequest;

  const InvoiceEntity({
    required this.id,
    required this.bolt11,
    required this.amountMsat,
    required this.description,
    required this.createdAt,
    this.expiresAt,
    this.isPaid = false,
    this.preimage,
    this.paymentHash,
    this.paymentRequest,
  });

  InvoiceEntity copyWith({
    String? id,
    String? bolt11,
    int? amountMsat,
    String? description,
    DateTime? createdAt,
    DateTime? expiresAt,
    bool? isPaid,
    String? preimage,
    String? paymentHash,
    String? paymentRequest,
  }) {
    return InvoiceEntity(
      id: id ?? this.id,
      bolt11: bolt11 ?? this.bolt11,
      amountMsat: amountMsat ?? this.amountMsat,
      description: description ?? this.description,
      createdAt: createdAt ?? this.createdAt,
      expiresAt: expiresAt ?? this.expiresAt,
      isPaid: isPaid ?? this.isPaid,
      preimage: preimage ?? this.preimage,
      paymentHash: paymentHash ?? this.paymentHash,
      paymentRequest: paymentRequest ?? this.paymentRequest,
    );
  }
}
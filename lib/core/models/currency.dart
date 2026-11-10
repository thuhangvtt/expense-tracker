class Currency {
  final String name;
  final String code;
  final String symbol;
  final String flagUrl;

  const Currency({
    required this.name,
    required this.code,
    required this.symbol,
    required this.flagUrl,
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'code': code,
      'symbol': symbol,
      'flagUrl': flagUrl,
    };
  }

  factory Currency.fromMap(Map<String, dynamic> map) {
    return Currency(
      name: map['name'] ?? '',
      code: map['code'] ?? '',
      symbol: map['symbol'] ?? '',
      flagUrl: map['flagUrl'] ?? '',
    );
  }
}

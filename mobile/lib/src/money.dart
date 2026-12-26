/// Amounts are whole US cents everywhere, so no total suffers from rounding.
String dollars(int cents) => '\$${cents ~/ 100}.${(cents % 100).toString().padLeft(2, '0')}';

/// [basisPoints] hundredths of a percent of [cents], rounded half up.
int portion(int cents, int basisPoints) => (cents * basisPoints + 5000) ~/ 10000;

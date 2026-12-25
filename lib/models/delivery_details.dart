/// Customer delivery details collected during checkout.
class DeliveryDetails {
  const DeliveryDetails({
    required this.fullName,
    required this.phoneNumber,
    required this.address,
    this.houseFlat = '',
    this.streetLocality = '',
    this.city = '',
    this.state = '',
    this.pincode = '',
    this.instructions = '',
  });

  final String fullName;
  final String phoneNumber;
  final String address;
  final String houseFlat;
  final String streetLocality;
  final String city;
  final String state;
  final String pincode;
  final String instructions;

  /// Human-readable full address combining optional structured fields.
  String get formattedAddress {
    final parts = <String>[
      if (houseFlat.trim().isNotEmpty) houseFlat.trim(),
      if (streetLocality.trim().isNotEmpty) streetLocality.trim(),
      address.trim(),
      if (city.trim().isNotEmpty) city.trim(),
      if (state.trim().isNotEmpty) state.trim(),
    ];
    final joined = parts.join(', ');
    if (pincode.trim().isNotEmpty) {
      return '$joined - ${pincode.trim()}';
    }
    return joined;
  }
}

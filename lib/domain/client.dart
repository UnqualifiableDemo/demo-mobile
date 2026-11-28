enum Civility {
  male('M.'),
  female('Mme.');

  const Civility(this.label);
  final String label;
}

enum CustomerType {
  individual('Particulier'),
  professional('Professionnel'),
  association('Association');

  const CustomerType(this.label);
  final String label;
}

class ClientDetails {
  ClientDetails({
    required this.civility,
    required String lastname,
    required String firstname,
    required String email,
    String? phone,
    String? city,
    required this.customerType,
    required this.emailNotifications,
    required this.smsNotifications,
  }) : lastname = lastname.trim(),
       firstname = firstname.trim(),
       email = email.trim(),
       phone = _optional(phone),
       city = _optional(city);

  final Civility civility;
  final String lastname;
  final String firstname;
  final String email;
  final String? phone;
  final String? city;
  final CustomerType customerType;
  final bool emailNotifications;
  final bool smsNotifications;

  String get fullName => '$firstname $lastname';

  static String? _optional(String? value) {
    final trimmed = value?.trim();
    return trimmed == null || trimmed.isEmpty ? null : trimmed;
  }
}

class Client extends ClientDetails {
  Client(this.id, ClientDetails details)
    : super(
        civility: details.civility,
        lastname: details.lastname,
        firstname: details.firstname,
        email: details.email,
        phone: details.phone,
        city: details.city,
        customerType: details.customerType,
        emailNotifications: details.emailNotifications,
        smsNotifications: details.smsNotifications,
      );

  final String id;
}

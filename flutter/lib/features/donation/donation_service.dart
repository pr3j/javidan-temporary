/// §27, §51: a clean abstraction so no payment provider is hardcoded into
/// the UI. Wire real providers (Ko-fi, GitHub Sponsors, Stripe, IBAN,
/// crypto, whatever you choose) by populating this list — the screen
/// itself never changes.
class DonationMethod {
  const DonationMethod({required this.label, required this.url});
  final String label;
  final String url;
}

abstract class DonationService {
  List<DonationMethod> availableMethods();
}

class ConfigurableDonationService implements DonationService {
  const ConfigurableDonationService({this.methods = const []});
  final List<DonationMethod> methods;

  @override
  List<DonationMethod> availableMethods() => methods;
}

/// The project's actual donation method: a single page on the creator's
/// own site where the visitor chooses their own payment method, entirely
/// at their own discretion. As of this writing that page is still being
/// built — the link is wired in now so it starts working the moment it
/// goes live, with no app update required.
class JavidanDonationService extends ConfigurableDonationService {
  const JavidanDonationService()
      : super(methods: const [DonationMethod(label: 'mh3n.com/donate', url: 'https://mh3n.com/donate')]);
}

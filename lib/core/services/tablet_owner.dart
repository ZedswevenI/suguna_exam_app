import 'package:managed_configurations/managed_configurations.dart';

/// The enrolment number the school's MDM has given this tablet to, or null on
/// any other device.
Future<String?> tabletOwner() async {
  try {
    final config = await ManagedConfigurations().getManagedConfigurations;
    final number = config?['enrollmentNumber']?.toString().trim();
    return number == null || number.isEmpty ? null : number;
  } catch (_) {
    return null;
  }
}

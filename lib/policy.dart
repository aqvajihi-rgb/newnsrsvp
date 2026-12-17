const appBase = 'https://mysmartsolution.co.in/webs/nsrsvp/';
const buildNumber = 51;
final base = Uri.parse(appBase);
bool trusted(Uri? url) => url != null && url.scheme == 'https' && url.host == base.host && url.port == base.port && url.userInfo.isEmpty && (url.path == base.path.substring(0,base.path.length-1) || url.path.startsWith(base.path)) && !url.pathSegments.any((s)=>s=='.'||s=='..'||s.contains('/')||s.contains('\\'));
String? nativeAction(Uri? url, Uri? current) {
  if (url==null||current==null||!trusted(url)||!trusted(current)||!url.path.startsWith(base.path)) return null;
  final action=url.path.substring(base.path.length);
  final path=current.path.replaceFirst(RegExp(r'/+$'),'');
  if(action=='__native/contacts' && (path== '${base.path}contacts'||path=='${base.path}rsvp-wizard')) return 'contacts';
  if(action=='__native/qr' && RegExp(r'/rsvp/[0-9a-fA-F-]{36}/checkin$').hasMatch(path)) return 'qr';
  if(action=='__native/push' && path=='${base.path}notifications') return 'push';
  if(action=='__native/flow' && RegExp(r'/whatsapp/flows/[0-9a-fA-F-]{36}/design$').hasMatch(path)) return 'flow';
  return null;
}

const maxContactSelection = 500;

/// Phone books often repeat one number with different spacing.
List<String> distinctNumbers(Iterable<String> numbers) {
  final seen = <String>{};
  return [
    for (final n in numbers)
      if (n.trim().isNotEmpty && seen.add(n.replaceAll(RegExp(r'[^0-9+]'), ''))) n
  ];
}

/// Search by name or email text, or by digits regardless of spaces and dashes.
bool contactMatches(String query, String name, Iterable<String> phones, Iterable<String> emails) {
  final q = query.toLowerCase().trim();
  if (q.isEmpty) return true;
  if (name.toLowerCase().contains(q) || emails.any((e) => e.toLowerCase().contains(q))) return true;
  final digits = q.replaceAll(RegExp(r'[\s().+-]'), '');
  return RegExp(r'^[0-9]+$').hasMatch(digits) && phones.any((p) => p.replaceAll(RegExp(r'[^0-9]'), '').contains(digits));
}

/// Pages with a phone-contact button, also when the server adds index.php or public to the address.
bool contactPage(Uri? url) {
  if (url == null || !trusted(url)) return false;
  final segments = url.pathSegments.where((s) => s.isNotEmpty).toList();
  return segments.isNotEmpty && (segments.last == 'contacts' || segments.last == 'rsvp-wizard');
}

/// One phone-book entry with only what the picker needs.
class PhoneEntry {
  PhoneEntry(this.id, String name, this.phones, this.emails)
      : name = name.trim().isNotEmpty ? name.trim() : (phones.isNotEmpty ? phones.first : (emails.isNotEmpty ? emails.first : 'No name'));
  factory PhoneEntry.fromMap(Map<Object?, Object?> row) => PhoneEntry(
      '${row['id']}',
      '${row['name'] ?? ''}',
      distinctNumbers([for (final v in (row['phones'] as List<Object?>? ?? const [])) '$v']),
      [for (final v in (row['emails'] as List<Object?>? ?? const [])) '$v']);
  final String id;
  final String name;
  final List<String> phones;
  final List<String> emails;
}

/// A barangay's name as headers show it: without a "(Pob.)" suffix, if
/// the server sends one (as some LGUs mark their Poblacion barangays), so
/// "Dao (Pob.)" would read "Dao". Every other suffix stays. Castilla's own
/// list has no suffixes: its town proper is simply "Poblacion".
///
/// Display only. Pickers, filters and anything sent to the server keep the
/// official name, which is what they match on.
String barangayDisplayName(String name) => name.replaceAll(RegExp(r'\s*\(Pob\.\)\s*$'), '').trim();

/// Small date helpers. Deliberately NOT a calendar-conversion library —
/// actual multi-calendar conversion logic belongs to the research-backed
/// content architecture described in the companion research document
/// (§15) and must not be invented here.
class JavidanDateUtils {
  JavidanDateUtils._();

  /// Gregorian day-of-year, used only to look up which archive record is
  /// "today" for the home screen's daily remembrance / reading rotation.
  /// This is a scheduling convenience, not a claim about calendar systems.
  static int gregorianDayOfYear([DateTime? date]) {
    final d = date ?? DateTime.now();
    final start = DateTime(d.year, 1, 1);
    return d.difference(start).inDays + 1;
  }
}

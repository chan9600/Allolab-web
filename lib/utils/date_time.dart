

DateTime formatDateTime(String timeString) {

  DateTime naive = DateTime.parse(timeString);


  DateTime utcDateTime = DateTime.utc(
    naive.year,
    naive.month,
    naive.day,
    naive.hour,
    naive.minute,
    naive.second,
    naive.millisecond,
    naive.microsecond,
  );


  return utcDateTime.toLocal();
}


  int calculateWeekDifference(DateTime date) {
  DateTime today = DateTime.now();
  DateTime oldDate = date;

  int differenceInDays = today.difference(oldDate).inDays;
  int differenceInWeeks = (differenceInDays / 7).floor();

  return differenceInWeeks % 40;
}


  String getPregnancyDuration(DateTime? lmpDate) {
    if (lmpDate == null) return "No LMP Date";
    final now = DateTime.now();
    final difference = now.difference(lmpDate);
    final weeks = difference.inDays ~/ 7;
    final days = difference.inDays % 7;
    return "$weeks weeks${days > 0 ? ' $days days' : ''}";
  }




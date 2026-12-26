import 'package:intl/intl.dart';

import '../../main.dart';

DateTime? convertStringToDateTime(String date) {
  if (date == '' || date == null) return null;
  String value = "";
  String value1 = "${DateTime.now().year}-";
  String value2 =
      "${DateTime.now().year}-${DateTime.now().month}-${DateTime.now().day} / ";
  String value3 =
      "${DateTime.now().subtract(Duration(days: 1)).year}-${DateTime.now().subtract(Duration(days: 1)).month}-${DateTime.now().subtract(Duration(days: 1)).day} / ";

  String stringDate = '';
  if (date.length <= 0) {
    stringDate = '';
    stringDate += '2009-10-10 / 10:10 PM';
  } else if (date[0] == 'Y') {
    stringDate = value3;
    stringDate += date.substring(10);
  } else if (date.length <= 9) {
    stringDate = value2;
    stringDate += date;
  } else if (date.length <= 17) {
    stringDate = value1;
    value1 = 'true';
    // print(date);
    stringDate += date;
  } else if (date.length <= 25) {
    stringDate = value;
    stringDate += date;
  } else {
    stringDate = '';
    stringDate += '2010-10-10 / 10:10 AM';
  }
  DateFormat format = new DateFormat("yyyy-MM-dd / h:mm a");
  DateFormat format2 = new DateFormat("yyyy-dd/MM - h:mm a");
  DateTime? finalDate;

  try {
    //DateTime finalDate;
    if (value1 == 'true')
      finalDate = format2.parse(stringDate);
    else
      finalDate = format.parse(stringDate);

    finalDate = finalDate.toLocal();
    finalDate = new DateTime(
        finalDate.year,
        finalDate.month,
        finalDate.day,
        finalDate.hour,
        finalDate.minute,
        finalDate.second,
        DateTime.now().millisecond,
        DateTime.now().microsecond);
  } catch (Ex) {
    //print('StringDateToDateTime Error Parsing');
    logger.e('StringDateToDateTime Error Parsing');
    print(Ex.toString());
  }
  return finalDate;
}

String? convertStringToYearMonthDay(String date) {
  if (date == '' || date == null) return null;
  String value = "";
  String value1 = "${DateTime.now().year}-";
  String value2 =
      "${DateTime.now().year}-${DateTime.now().month}-${DateTime.now().day} / ";
  String value3 =
      "${DateTime.now().subtract(Duration(days: 1)).year}-${DateTime.now().subtract(Duration(days: 1)).month}-${DateTime.now().subtract(Duration(days: 1)).day} / ";

  String stringDate = '';
  if (date.length <= 0) {
    stringDate = '';
    stringDate += '2009-10-10 / 10:10 PM';
  } else if (date[0] == 'Y') {
    stringDate = value3;
    stringDate += date.substring(10);
  } else if (date.length <= 9) {
    stringDate = value2;
    stringDate += date;
  } else if (date.length <= 17) {
    stringDate = value1;
    value1 = 'true';
    // print(date);
    stringDate += date;
  } else if (date.length <= 25) {
    stringDate = value;
    stringDate += date;
  } else {
    stringDate = '';
    stringDate += '2010-10-10 / 10:10 AM';
  }
  DateFormat format = new DateFormat("yyyy-MM-dd / h:mm a");
  DateFormat format2 = new DateFormat("yyyy-dd/MM - h:mm a");
  late DateTime finalDate;

  try {
    //DateTime finalDate;
    if (value1 == 'true')
      finalDate = format2.parse(stringDate);
    else
      finalDate = format.parse(stringDate);

    finalDate = finalDate.toLocal();
    finalDate = new DateTime(
      finalDate.year,
      finalDate.month,
      finalDate.day,
    );
  } catch (Ex) {
    //print('StringDateToDateTime Error Parsing');
    logger.e('StringDateToDateTime Error Parsing');
    print(Ex.toString());
  }
  return finalDate.year.toString() +
      "/" +
      finalDate.month.toString() +
      "/" +
      finalDate.day.toString();
}

int? convertStringToDay(String? date) {
  if (date == '' || date == null) return null;
  String value = "";
  String value1 = "${DateTime.now().year}-";
  String value2 =
      "${DateTime.now().year}-${DateTime.now().month}-${DateTime.now().day} / ";
  String value3 =
      "${DateTime.now().subtract(Duration(days: 1)).year}-${DateTime.now().subtract(Duration(days: 1)).month}-${DateTime.now().subtract(Duration(days: 1)).day} / ";

  String stringDate = '';
  if (date.length <= 0) {
    stringDate = '';
    stringDate += '2009-10-10 / 10:10 PM';
  } else if (date[0] == 'Y') {
    stringDate = value3;
    stringDate += date.substring(10);
  } else if (date.length <= 9) {
    stringDate = value2;
    stringDate += date;
  } else if (date.length <= 17) {
    stringDate = value1;
    value1 = 'true';
    // print(date);
    stringDate += date;
  } else if (date.length <= 25) {
    stringDate = value;
    stringDate += date;
  } else {
    stringDate = '';
    stringDate += '2010-10-10 / 10:10 AM';
  }
  DateFormat format = new DateFormat("yyyy-MM-dd / h:mm a");
  DateFormat format2 = new DateFormat("yyyy-dd/MM - h:mm a");
  late DateTime finalDate;

  try {
    //DateTime finalDate;
    if (value1 == 'true')
      finalDate = format2.parse(stringDate);
    else
      finalDate = format.parse(stringDate);

    finalDate = finalDate.toLocal();
    finalDate = new DateTime(
      finalDate.year,
      finalDate.month,
      finalDate.day,
    );
  } catch (Ex) {
    //print('StringDateToDateTime Error Parsing');
    logger.e('StringDateToDateTime Error Parsing');
    print(Ex.toString());
  }
  return finalDate.day;
}

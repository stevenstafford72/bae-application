const monthNamesFull = [
  'January', 'February', 'March', 'April', 'May', 'June',
  'July', 'August', 'September', 'October', 'November', 'December'
];

String formatFullDate(DateTime d) {
  return '${monthNamesFull[d.month - 1]} ${d.day}';
}
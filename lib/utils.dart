String timeAgo(DateTime t, {bool short = false}) {
  final d = DateTime.now().difference(t);
  if (d.inSeconds < 60) return short ? 'now' : 'Just now';
  if (d.inMinutes < 60) return short ? '${d.inMinutes}m' : '${d.inMinutes} minutes ago';
  if (d.inHours < 24) return short ? '${d.inHours}h' : '${d.inHours} hours ago';
  if (d.inDays < 7) return short ? '${d.inDays}d' : '${d.inDays} days ago';
  return short ? '${d.inDays ~/ 7}w' : '${d.inDays ~/ 7} weeks ago';
}

String compact(int n) {
  if (n >= 1000000) return '${(n / 1000000).toStringAsFixed(n % 1000000 == 0 ? 0 : 1)}M';
  if (n >= 10000) return '${(n / 1000).toStringAsFixed(n % 1000 == 0 ? 0 : 1)}K';
  return withCommas(n);
}

String withCommas(int n) {
  final s = n.toString();
  final b = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write(',');
    b.write(s[i]);
  }
  return b.toString();
}

String hhmm(DateTime t) {
  final h = t.hour % 12 == 0 ? 12 : t.hour % 12;
  final m = t.minute.toString().padLeft(2, '0');
  return '$h:$m ${t.hour < 12 ? 'AM' : 'PM'}';
}

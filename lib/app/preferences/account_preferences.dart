class AccountPreferences {
  const AccountPreferences({
    required this.timeZone,
    this.currency,
    this.language,
  });

  final String timeZone;
  final String? currency;
  final String? language;
}

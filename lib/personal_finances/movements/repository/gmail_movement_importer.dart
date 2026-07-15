abstract interface class GmailMovementImporter {
  Future<List<String>> sync(String gmailAccessToken);
}

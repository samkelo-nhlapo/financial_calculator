class EncryptedBackupEnvelope {
  const EncryptedBackupEnvelope({
    required this.version,
    required this.backupSchemaVersion,
    required this.appVersion,
    required this.cipher,
    required this.keyDerivation,
    required this.keyDerivationIterations,
    required this.saltBase64,
    required this.nonceBase64,
    required this.cipherTextBase64,
    required this.macBase64,
  });

  static const String format = 'financial_calculator_encrypted_backup';
  static const int currentVersion = 1;
  static const String cipherName = 'AES-256-GCM';
  static const String keyDerivationName = 'PBKDF2-HMAC-SHA256';

  final int version;
  final int backupSchemaVersion;
  final String appVersion;
  final String cipher;
  final String keyDerivation;
  final int keyDerivationIterations;
  final String saltBase64;
  final String nonceBase64;
  final String cipherTextBase64;
  final String macBase64;

  Map<String, dynamic> toJson() {
    return {
      'format': format,
      'version': version,
      'backupSchemaVersion': backupSchemaVersion,
      'appVersion': appVersion,
      'cipher': cipher,
      'keyDerivation': keyDerivation,
      'keyDerivationIterations': keyDerivationIterations,
      'salt': saltBase64,
      'nonce': nonceBase64,
      'cipherText': cipherTextBase64,
      'mac': macBase64,
    };
  }

  factory EncryptedBackupEnvelope.fromJson(Map<String, dynamic> json) {
    final version = (json['version'] as num?)?.toInt() ?? 1;
    if (version > currentVersion) {
      throw FormatException(
        'Unsupported encrypted backup version: $version',
      );
    }

    if (!isEncryptedEnvelopeMap(json)) {
      throw const FormatException('Backup file is not an encrypted backup.');
    }

    return EncryptedBackupEnvelope(
      version: version,
      backupSchemaVersion: (json['backupSchemaVersion'] as num?)?.toInt() ?? 1,
      appVersion: json['appVersion'] as String? ?? '',
      cipher: json['cipher'] as String? ?? '',
      keyDerivation: json['keyDerivation'] as String? ?? '',
      keyDerivationIterations:
          (json['keyDerivationIterations'] as num?)?.toInt() ?? 0,
      saltBase64: json['salt'] as String? ?? '',
      nonceBase64: json['nonce'] as String? ?? '',
      cipherTextBase64: json['cipherText'] as String? ?? '',
      macBase64: json['mac'] as String? ?? '',
    );
  }

  static bool isEncryptedEnvelopeMap(Map<String, dynamic> json) {
    return json['format'] == format &&
        json['cipher'] == cipherName &&
        json['keyDerivation'] == keyDerivationName &&
        json['salt'] is String &&
        json['nonce'] is String &&
        json['cipherText'] is String &&
        json['mac'] is String;
  }
}

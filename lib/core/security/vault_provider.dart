import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'secure_vault.dart';

/// Coffre des identifiants Xtream (RG6).
final secureVaultProvider = Provider<SecureVault>((ref) => SecureVault());

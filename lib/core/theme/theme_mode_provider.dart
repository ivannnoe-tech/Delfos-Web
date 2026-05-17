import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Holds the active [ThemeMode] for the app shell.
///
/// Defaults to light — the canonical visual reference is a light product.
/// Dark mode is opt-in via the topbar theme toggle.
final themeModeProvider = StateProvider<ThemeMode>((ref) => ThemeMode.light);

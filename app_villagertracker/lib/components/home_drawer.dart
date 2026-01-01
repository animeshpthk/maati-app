import 'dart:async';
import 'dart:convert';

import 'package:app_villagertracker/l10n/app_localizations.dart';
import 'package:app_villagertracker/models/user.dart';
import 'package:app_villagertracker/services/api.dart';
import 'package:app_villagertracker/services/logger.dart';
import 'package:app_villagertracker/services/secure_storage.dart';
import 'package:app_villagertracker/theme/theme.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

class ProfileDrawer extends StatefulWidget {
  final VoidCallback? toggleTheme;
  final VoidCallback? toggleLocale;

  const ProfileDrawer({super.key, this.toggleTheme, this.toggleLocale});

  @override
  State<ProfileDrawer> createState() => _ProfileDrawerState();
}

class _ProfileDrawerState extends State<ProfileDrawer> {
  bool reauthing = false;
  AppLogger logger = AppLogger();
  Widget _buildDetail(BuildContext context, String label, String value) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: scheme.onSurface, // heading text
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(color: scheme.onSurfaceVariant), // value text
          ),
          Divider(color: scheme.outlineVariant),
        ],
      ),
    );
  }

  User? user;
  late Timer _timer;
  Duration _remaining = Duration.zero;

  DateTime? expiresAt;
  final formatter = DateFormat('EEE, d MMM yyyy HH:mm:ss');

  void _getUser() async {
    User? tempusr = await AuthStorage.instance.getUser();
    setState(() {
      user = tempusr;
    });
  }

  DateTime? getExpiryTimeFromToken(String? token) {
    try {
      if (token == null) return null;
      final parts = token.split('.');
      if (parts.length != 3) return null;

      final payload = parts[1];
      final normalized = base64Url.normalize(payload);
      final payloadMap = json.decode(utf8.decode(base64Url.decode(normalized)));

      if (payloadMap is Map<String, dynamic> && payloadMap.containsKey('exp')) {
        // 'iat' is usually seconds since epoch
        return DateTime.fromMillisecondsSinceEpoch(payloadMap['exp'] * 1000);
      }
    } catch (_) {
      // invalid token format
    }
    return null;
  }

  void getIssuedAt() async {
    final gexp = getExpiryTimeFromToken(
      await AuthStorage.instance.getAccessToken(),
    );

    setState(() {
      expiresAt = gexp;
    });
  }

  void _updateRemaining(DateTime dt) {
    final now = DateTime.now();
    setState(() {
      _remaining = dt.difference(now);
      if (_remaining.isNegative) _remaining = Duration.zero; // expired
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  String _formatDuration(Duration d) {
    final hours = d.inHours;
    final minutes = d.inMinutes % 60;
    final seconds = d.inSeconds % 60;
    return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  void initState() {
    super.initState();
    _getUser();
    getIssuedAt();
    _updateRemaining(expiresAt ?? DateTime.now());

    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      _updateRemaining(expiresAt ?? DateTime.now());
    });
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Drawer(
      child: SafeArea(
        child: Stack(
          children: [
            if (reauthing)
              Center(
                child: Container(
                  width: double.infinity,
                  height: double.infinity,
                  color: Colors.black54,
                  child: Center(child: CircularProgressIndicator()),
                ),
              ),

            ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const SizedBox(height: 10),

                _buildDetail(context, "User Name", user?.name ?? "Loading"),
                _buildDetail(context, "User Id", user?.userId ?? "Loading"),
                _buildDetail(
                  context,
                  "User Rank",
                  user?.role.displayName ?? "Loading",
                ),
                _buildDetail(context, "Mobile", user?.mobile ?? "Loading"),
                _buildDetail(context, "Email", user?.email ?? "Loading"),
                _buildDetail(
                  context,
                  "Villages",
                  user?.villageID.join(', ') ?? "Loading",
                ),

                // _buildDetail(context, "Last Login IP", "1.6.29.197"),
                // _buildDetail(context, "Last Login Device", "MAATI/1.0 (Android)"),
                const SizedBox(height: 12),
                Text(
                  _remaining > Duration.zero
                      ? 'Session expires in: ${_formatDuration(_remaining)}'
                      : 'Session expired',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: scheme.onSurfaceVariant,
                  ),
                ),

                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () async {
                    setState(() {
                      reauthing = true;
                    });
                    await SingletonApiClient.apiClient
                        .refresh()
                        .then((response) async {
                          if (response.token != null &&
                              response.token!.isNotEmpty) {
                            await AuthStorage.instance.setAccessToken(
                              response.token!,
                            );
                            await AuthStorage.instance.setUser(response.user!);
                          } else {
                            AuthStorage.instance.clearAll();
                            if (context.mounted) {
                              context.pushReplacement(
                                "/home?refresh=${DateTime.now().millisecondsSinceEpoch.toString()}",
                              );
                            }
                          }
                        })
                        .catchError((error) {
                          if (error is DioException &&
                              (error.response!.statusCode == 401 ||
                                  error.response!.statusCode == 403)) {
                            AuthStorage.instance.clearAll();
                          } else if (error is DioException) {
                            logger.e(error: error, error.error);
                          } else {
                            logger.e(error, error: error);
                          }
                          if (context.mounted) {
                            context.pushReplacement(
                              "/home?refresh=${DateTime.now().millisecondsSinceEpoch.toString()}",
                            );
                          }
                        });
                    setState(() {
                      reauthing = false;
                    });
                    if (context.mounted) Navigator.of(context).pop();
                  },
                  child: const Text("Re-Authenticate Employee"),
                ),
                const SizedBox(height: 10),
                ElevatedButton(
                  onPressed: _logoutConfirmation,
                  child: const Text("Logout"),
                ),
                const SizedBox(height: 10),

                ElevatedButton(
                  onPressed: widget.toggleTheme,
                  child: const Text("Change Theme"),
                ),
                const SizedBox(height: 10),
                ElevatedButton(
                  onPressed: widget.toggleLocale,
                  child: Text(
                    AppLocalizations.of(context)?.switchToHindi ??
                        "Switch to English",
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _logoutConfirmation() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text("Log Out"),
          content: Text("Are you sure you want to logout?"),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () {
                AuthStorage.instance.clearAll();
                context.go('/welcome');
                Future.microtask(() {
                  if (context.mounted) context.push('/welcome/login');
                });
              },
              style: context.buttons.delete,
              child: Text("Log Out"),
            ),
          ],
        );
      },
    );
  }
}

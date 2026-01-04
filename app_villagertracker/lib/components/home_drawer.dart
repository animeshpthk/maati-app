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
              color: scheme.onSurface,
            ),
          ),
          const SizedBox(height: 2),
          Text(value, style: TextStyle(color: scheme.onSurfaceVariant)),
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
        return DateTime.fromMillisecondsSinceEpoch(payloadMap['exp'] * 1000);
      }
    } catch (_) {}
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
      if (_remaining.isNegative) _remaining = Duration.zero;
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

  Future<void> _handleReauth() async {
    setState(() => reauthing = true);

    try {
      final response = await SingletonApiClient.apiClient.refresh();
      if (response.token != null && response.token!.isNotEmpty) {
        await AuthStorage.instance.setAccessToken(response.token!);
        await AuthStorage.instance.setUser(response.user!);
      } else {
        await AuthStorage.instance.clearAll();
        if (context.mounted) {
          context.pushReplacement(
            "/home?refresh=${DateTime.now().millisecondsSinceEpoch.toString()}",
          );
        }
      }
    } catch (error) {
      if (error is DioException) {
        if (error.response?.statusCode == 401 ||
            error.response?.statusCode == 403) {
          await AuthStorage.instance.clearAll();
        } else {
          logger.e(error: error, error.error);
        }
      } else {
        logger.e(error, error: error);
      }

      if (context.mounted) {
        context.pushReplacement(
          "/home?refresh=${DateTime.now().millisecondsSinceEpoch.toString()}",
        );
      }
    } finally {
      if (mounted) {
        setState(() => reauthing = false);
      }
      if (context.mounted) {
        Navigator.of(context).pop();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final localizations = AppLocalizations.of(context);

    return Drawer(
      child: Stack(
        children: [
          SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const SizedBox(height: 10),

                _buildDetail(
                  context,
                  localizations?.userName ?? "User Name",
                  user?.name ?? "Loading",
                ),
                _buildDetail(
                  context,
                  localizations?.userId ?? "User Id",
                  user?.userId ?? "Loading",
                ),
                _buildDetail(
                  context,
                  localizations?.userRank ?? "User Rank",
                  user?.role.displayName(context) ?? "Loading",
                ),
                _buildDetail(
                  context,
                  localizations?.mobile ?? "Mobile",
                  user?.mobile ?? "Loading",
                ),
                _buildDetail(
                  context,
                  localizations?.email ?? "Email",
                  user?.email ?? "Loading",
                ),
                _buildDetail(
                  context,
                  localizations?.villages ?? "Villages",
                  user?.villageID.join(', ') ?? "Loading",
                ),

                const SizedBox(height: 12),
                Text(
                  _remaining > Duration.zero
                      ? '${localizations?.sessionExpiresIn ?? "Session expires in"}: ${_formatDuration(_remaining)}'
                      : 'Session expired',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: scheme.onSurfaceVariant,
                  ),
                ),

                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: reauthing ? null : _handleReauth,
                  child: Text(
                    localizations?.reAuthenticateEmployee ??
                        "Re-Authenticate Employee",
                  ),
                ),
                const SizedBox(height: 10),
                ElevatedButton(
                  onPressed: _logoutConfirmation,
                  child: Text(localizations?.logout ?? "Logout"),
                ),
                const SizedBox(height: 10),

                ElevatedButton(
                  onPressed: widget.toggleTheme,
                  child: Text(localizations?.changeTheme ?? "Change Theme"),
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
          ),

          // Loading overlay
          if (reauthing)
            Positioned.fill(
              child: Container(
                color: Colors.black.withOpacity(0.7),
                child: SafeArea(
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.surface,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.2),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            width: 50,
                            height: 50,
                            child: CircularProgressIndicator(
                              strokeWidth: 3,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Theme.of(context).colorScheme.primary,
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          // Text(
                          //   //localizations?.reAuthenticating ??
                          //   "Re-authenticating...",
                          //   style: TextStyle(
                          //     fontSize: 16,
                          //     fontWeight: FontWeight.w600,
                          //     color: Theme.of(context).colorScheme.onSurface,
                          //   ),
                          // ),
                          // const SizedBox(height: 8),
                          Text(
                            //localizations?.pleaseWait ??
                            localizations?.pleaseWait ?? "Please wait a moment",
                            style: TextStyle(
                              fontSize: 14,
                              color: Theme.of(
                                context,
                              ).colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  void _logoutConfirmation() {
    showDialog(
      context: context,
      builder: (context) {
        final localizations = AppLocalizations.of(context);
        return AlertDialog(
          title: Text(localizations?.logout ?? "Log Out"),
          content: Text(
            localizations?.logoutCnf ?? "Are you sure you want to logout?",
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: Text(localizations?.cancel ?? "Cancel"),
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
              child: Text(localizations?.logout ?? "Log Out"),
            ),
          ],
        );
      },
    );
  }
}

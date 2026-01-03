import 'package:app_villagertracker/l10n/app_localizations.dart';
import 'package:app_villagertracker/main.dart';
import 'package:app_villagertracker/models/login.dart';
import 'package:app_villagertracker/models/user.dart';
import 'package:app_villagertracker/services/api.dart';
import 'package:app_villagertracker/services/secure_storage.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:app_villagertracker/services/logger.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

class FormWidget extends StatefulWidget {
  final Function(bool) isLoading;
  const FormWidget({super.key, required this.isLoading});

  @override
  State<FormWidget> createState() => _FormWidgetState();
}

class _FormWidgetState extends State<FormWidget> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  AppLogger logger = AppLogger();
  bool _obscureText = true;
  Rank _selectedRole = Rank.forestGuard;
  String _mobilenumber = "";
  String _officerId = "";
  String _password = "";
  String? _serverError;

  void onSubmit() async {
    if (_formKey.currentState!.validate()) {
      widget.isLoading(true);
      _formKey.currentState!.save();
      final LoginRequest loginreq = LoginRequest(
        role: _selectedRole,
        mobile_number: _mobilenumber,
        password: _password,
        emp_id: _officerId,
      );
      setState(() {
        _serverError = null;
      });
      await SingletonApiClient.apiClient
          .login(loginreq)
          .then((response) {
            AuthStorage.instance.setAccessToken(response.token!);
            AuthStorage.instance.setUser(response.user!);
            if (mounted) {
              widget.isLoading(false);
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text("Successful Login")));
              context.read<AccessLevelProvider>().setAccessLevel(
                response.user!.role.status,
              );
              context.go('/home');
            }
          })
          .catchError((error) {
            if (error is DioException) {
              setState(() {
                _serverError = error.error.toString();
              });
            } else {
              setState(() {
                _serverError = "Unexpected Error";
              });
            }
            widget.isLoading(false);
            logger.e(error: error, error is DioException ? error.error : error);
          });
    }
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    final List<DropdownMenuEntry<Rank>> dropdownMenuEntries = [
      for (final rank in Rank.values)
        DropdownMenuEntry<Rank>(value: rank, label: rank.displayName(context)),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final height = constraints.maxHeight.isFinite
            ? constraints.maxHeight
            : MediaQuery.of(context).size.height;

        final smallGap = height * 0.015;
        final mediumGap = height * 0.025;
        final largeGap = height * 0.05;

        return ConstrainedBox(
          constraints: BoxConstraints(maxHeight: height),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (_serverError != null) ...[
                  Text(_serverError!, style: TextStyle(color: Colors.red)),
                  SizedBox(height: 20),
                ],
                DropdownMenuFormField(
                  dropdownMenuEntries: dropdownMenuEntries,
                  initialSelection: _selectedRole,
                  label: Text(localizations?.selectRole ?? "Select Role"),
                  expandedInsets: EdgeInsets.zero,
                  validator: (value) {
                    if (value == null) return "Required";
                    return null;
                  },
                  onSelected: (value) {
                    setState(() {
                      _selectedRole = value ?? Rank.forestGuard;
                    });
                  },
                ),
                SizedBox(height: mediumGap),

                TextFormField(
                  decoration: InputDecoration(
                    hintText: localizations?.mobile ?? "Mobile",
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.phone,
                  onSaved: (value) {
                    setState(() {
                      _mobilenumber = value!;
                    });
                  },
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return "Required";
                    } else if (value.length != 10) {
                      return "Enter 10-digit Mobile Number";
                    } else {
                      return null;
                    }
                  },
                ),
                SizedBox(height: smallGap),

                TextFormField(
                  decoration: InputDecoration(
                    hintText: localizations?.officerID ?? "Officer ID",
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) return "Required";
                    return null;
                  },
                  onSaved: (value) {
                    setState(() {
                      _officerId = value!;
                    });
                  },
                ),
                SizedBox(height: smallGap),

                TextFormField(
                  decoration: InputDecoration(
                    hintText: localizations?.password ?? "Password",
                    border: OutlineInputBorder(),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscureText ? Icons.visibility_off : Icons.visibility,
                      ),
                      onPressed: () {
                        setState(() {
                          _obscureText = !_obscureText;
                        });
                        AppLogger logger = AppLogger();
                        logger.i(_obscureText);
                      },
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) return "Required";
                    return null;
                  },
                  onSaved: (value) {
                    setState(() {
                      _password = value!;
                    });
                  },
                  obscureText: _obscureText,
                  keyboardType: TextInputType.visiblePassword,
                ),
                SizedBox(height: largeGap),

                Hero(
                  tag: "loginButton",
                  child: ElevatedButton(
                    onPressed: onSubmit,
                    child: Text(localizations?.login ?? "Login"),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

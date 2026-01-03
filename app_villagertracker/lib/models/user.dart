import 'package:app_villagertracker/l10n/app_localizations.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:flutter/material.dart';
part 'user.g.dart';

enum Rank { forestGuard, rangeAssistant, rangeOfficer, assistantDirector }

extension RankExtension on Rank {
  String displayName(BuildContext context) {
    final loc = AppLocalizations.of(context);
    switch (this) {
      case Rank.forestGuard:
        return loc?.forestGuard ?? 'Forest Guard';
      case Rank.rangeAssistant:
        return loc?.rangeAssistant ?? 'Range Assistant';
      case Rank.rangeOfficer:
        return loc?.rangeOfficer ?? 'Range Officer';
      case Rank.assistantDirector:
        return loc?.assistantDirector ?? 'Assistant Director';
    }
  }

  String get outputName {
    switch (this) {
      case Rank.forestGuard:
        return 'fg';
      case Rank.rangeAssistant:
        return 'ra';
      case Rank.rangeOfficer:
        return 'ro';
      case Rank.assistantDirector:
        return 'ad';
    }
  }

  int get status {
    switch (this) {
      case Rank.forestGuard:
        return 1;
      case Rank.rangeAssistant:
        return 2;
      case Rank.rangeOfficer:
        return 3;
      case Rank.assistantDirector:
        return 4;
    }
  }

  static Rank fromOutputName(String name) {
    switch (name) {
      case 'fg':
        return Rank.forestGuard;
      case 'ra':
        return Rank.rangeAssistant;
      case 'ro':
        return Rank.rangeOfficer;
      case 'ad':
        return Rank.assistantDirector;
      default:
        throw ArgumentError('Invalid rank output name: $name');
    }
  }

  static Rank fromStatus(int status) {
    switch (status) {
      case 1:
        return Rank.forestGuard;
      case 2:
        return Rank.rangeAssistant;
      case 3:
        return Rank.rangeOfficer;
      case 4:
        return Rank.assistantDirector;
      default:
        throw ArgumentError('Invalid rank status: $status');
    }
  }
}

Rank rankFromJson(String str) => RankExtension.fromOutputName(str);
String rankToJson(Rank rank) => rank.outputName;

@JsonSerializable()
class User {
  final bool activated;
  final bool deleted;
  final String email;
  final String mobile;
  final String name;
  @JsonKey(fromJson: rankFromJson, toJson: rankToJson)
  final Rank role;
  final String userId;
  final bool verified;
  final List<String> villageID;

  User({
    required this.activated,
    required this.deleted,
    required this.email,
    required this.userId,
    required this.name,
    required this.role,
    required this.verified,
    required this.villageID,
    required this.mobile,
  });

  factory User.fromJson(Map<String, dynamic> json) => _$UserFromJson(json);

  Map<String, dynamic> toJson() => _$UserToJson(this);
}

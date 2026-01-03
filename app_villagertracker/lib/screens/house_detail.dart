import 'package:app_villagertracker/components/custom_list_tile_for_homes.dart';
import 'package:app_villagertracker/l10n/app_localizations.dart';
import 'package:app_villagertracker/main.dart';
import 'package:app_villagertracker/models/house.dart';
import 'package:app_villagertracker/services/logger.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

class HouseDetailsScreen extends StatefulWidget {
  final String userId;
  final String villageId;
  final House house;
  const HouseDetailsScreen({
    super.key,
    required this.userId,
    required this.villageId,
    required this.house,
  });

  @override
  State<HouseDetailsScreen> createState() => _HouseDetailsScreenState();
}

class _HouseDetailsScreenState extends State<HouseDetailsScreen> {
  bool isLoading = false;
  bool isError = false;
  final AppLogger logger = AppLogger();

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final size = MediaQuery.of(context).size;
    final scaleW = size.width / 400; // baseline width
    final scaleH = size.height / 800; // baseline height
    final userStatus = context.watch<AccessLevelProvider>().accessLevel;

    return Scaffold(
      appBar: AppBar(title: Text(widget.house.mukhiyaName)),
      body: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: 16 * scaleW,
          vertical: 12 * scaleH,
        ),
        child: ListView(
          children: [
            if (!isLoading && !isError) ...[
              _buildRow(
                "${loc?.mukhiyaName ?? "Mukhiya Name"}:",
                widget.house.mukhiyaName,
              ),
              _buildRow(
                "${loc?.familyId ?? "Family ID"}:",
                widget.house.familyId,
              ),
              SizedBox(height: 20 * scaleH),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      loc?.homes ?? "Homes",
                      style: Theme.of(context).textTheme.displayLarge?.copyWith(
                        fontSize: 24 * scaleW,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  Text(
                    "(${widget.house.numberOfHome})",
                    style: Theme.of(context).textTheme.displayLarge?.copyWith(
                      fontSize: 24 * scaleW,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
              SizedBox(height: 16 * scaleH),
              ListView.builder(
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                itemCount: widget.house.homeDetails.length,
                itemBuilder: (context, index) => CustomListTileForHomes(
                  home: widget.house.homeDetails[index],
                  onTap: () async {
                    await context.push(
                      '/houses/${widget.villageId}/${widget.userId}/${widget.house.plotId}/homes/${widget.house.typeId}/${widget.house.homeDetails[index].homeId}',
                      extra: widget.house.homeDetails[index],
                    );
                  },
                ),
              ),
            ],
            if (isLoading && !isError)
              ConstrainedBox(
                constraints: BoxConstraints(maxHeight: size.height),
                child: Center(
                  child: CircularProgressIndicator(strokeWidth: 4 * scaleW),
                ),
              ),
            if (isError)
              ConstrainedBox(
                constraints: BoxConstraints(maxHeight: size.height),
                child: Center(
                  child: Icon(
                    Icons.warning,
                    color: Colors.white.withValues(alpha: 0.3),
                    size: 120 * scaleW,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

Widget _buildRow(String label, String value) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 4.0),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
        Text(value),
      ],
    ),
  );
}

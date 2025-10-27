import 'package:app_villagertracker/components/custom_list_tile_for_homes.dart';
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
              Text(
                widget.house.mukhiyaName,
                style: Theme.of(context).textTheme.displayLarge?.copyWith(
                  fontSize: 28 * scaleW,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 20 * scaleH),
              _buildRow(
                "Village ID:",
                widget.house.villageId.toString(),
                scaleW,
              ),
              _buildRow(
                "No of Houses:",
                widget.house.numberOfHome.toString(),
                scaleW,
              ),

              SizedBox(height: 30 * scaleH),
              Text(
                "Homes",
                style: Theme.of(context).textTheme.displayLarge?.copyWith(
                  fontSize: 24 * scaleW,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 16 * scaleH),
              ListView.builder(
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                itemCount: widget.house.homeDetails.length,
                itemBuilder: (context, index) => Padding(
                  padding: EdgeInsets.symmetric(vertical: 8 * scaleH),
                  child: CustomListTileForHomes(
                    home: widget.house.homeDetails[index],
                    onTap: () async {
                      await context.push(
                        '/houses/${widget.villageId}/${widget.userId}/${widget.house.plotId}/homes/${widget.house.typeId}/${widget.house.homeDetails[index].homeId}',
                        extra: widget.house.homeDetails[index],
                      );
                    },
                  ),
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

  Widget _buildRow(String label, String value, double scaleW) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4 * scaleW),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Flexible(
            flex: 2,
            child: Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14 * scaleW,
              ),
            ),
          ),
          Flexible(
            flex: 3,
            child: Text(value, style: TextStyle(fontSize: 14 * scaleW)),
          ),
        ],
      ),
    );
  }
}

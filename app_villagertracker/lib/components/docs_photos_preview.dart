import 'package:flutter/material.dart';

class DocumentPreviewBottomSheet extends StatelessWidget {
  final bool showPhotos;

  const DocumentPreviewBottomSheet({this.showPhotos = false, super.key});

  @override
  Widget build(BuildContext context) {
    final ScrollController _scrollController = ScrollController();

    return LayoutBuilder(
      builder: (context, constraints) {
        final double maxWidth = constraints.maxWidth;
        final double maxHeight = constraints.maxHeight;

        // More conservative sizing to prevent overflow on large screens
        final double sheetHeight = (maxHeight * 0.22).clamp(200.0, 280.0);
        final double iconSize = (maxWidth * 0.1).clamp(50.0, 70.0);
        final double cardWidth = (maxWidth * 0.2).clamp(90.0, 130.0);
        final double titleFontSize = (maxWidth * 0.04).clamp(16.0, 20.0);
        final double itemFontSize = (maxWidth * 0.03).clamp(10.0, 14.0);
        final double padding = (maxWidth * 0.03).clamp(12.0, 16.0);

        return SizedBox(
          height: sheetHeight,
          child: Container(
            padding: EdgeInsets.all(padding),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(24.0),
                topRight: Radius.circular(24.0),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black26,
                  blurRadius: 10.0,
                  spreadRadius: 0.5,
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  showPhotos ? 'Photos' : 'Documents',
                  style: TextStyle(
                    fontSize: titleFontSize,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                Flexible(
                  child: Scrollbar(
                    thumbVisibility: false,
                    controller: _scrollController,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      controller: _scrollController,
                      itemCount: showPhotos ? 5 : 5,
                      itemBuilder: (context, index) {
                        return Card(
                          elevation: 0, // No elevation
                          color: Colors
                              .grey[50], // Subtle background instead of elevation
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8.0),
                            side: BorderSide(
                              color: Colors.grey[300]!,
                              width: 1,
                            ),
                          ),
                          child: InkWell(
                            onTap: () {},
                            child: Container(
                              width: cardWidth,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 12,
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    showPhotos
                                        ? Icons.image
                                        : Icons.picture_as_pdf,
                                    size: iconSize,
                                    color: Colors.grey[700],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    showPhotos
                                        ? 'Photo ${index + 1}'
                                        : 'Doc ${index + 1}',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(fontSize: itemFontSize),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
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

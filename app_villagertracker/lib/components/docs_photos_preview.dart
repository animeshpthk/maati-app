import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:cached_network_image/cached_network_image.dart';

class DocumentPreviewBottomSheet extends StatelessWidget {
  final List<String> urls;
  final bool showPhotos;

  const DocumentPreviewBottomSheet({
    required this.urls,
    this.showPhotos = false,
    super.key,
  });

  bool _isImageUrl(String url) {
    final uri = Uri.tryParse(url);
    if (uri == null) return false;

    final imageExtensions = ['.jpg', '.jpeg', '.png', '.gif', '.bmp', '.webp'];
    final path = uri.path.toLowerCase();

    return imageExtensions.any((ext) => path.endsWith(ext));
  }

  bool _isHttpOrHttpsUrl(String url) {
    final lowerUrl = url.toLowerCase();
    return lowerUrl.startsWith('http://') || lowerUrl.startsWith('https://');
  }

  bool _isHttpsUrl(String url) {
    return url.toLowerCase().startsWith('https://');
  }

  Future<void> _launchUrl(String url, BuildContext context) async {
    // Only launch HTTP/HTTPS URLs, show warning for others
    if (!_isHttpOrHttpsUrl(url)) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Cannot open this URL type in browser'),
            duration: Duration(seconds: 2),
          ),
        );
      }
      return;
    }

    final uri = Uri.tryParse(url);
    if (uri == null) return;

    try {
      if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Could not launch $url'),
              duration: const Duration(seconds: 2),
            ),
          );
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final ScrollController scrollController = ScrollController();

    return LayoutBuilder(
      builder: (context, constraints) {
        final double maxWidth = constraints.maxWidth;
        final double maxHeight = constraints.maxHeight;

        // Conservative sizing with minimum constraints
        final double sheetHeight = (maxHeight * 0.22).clamp(200.0, 280.0);
        final double iconSize = (maxWidth * 0.1).clamp(
          40.0,
          60.0,
        ); // Reduced max
        final double cardWidth = (maxWidth * 0.22).clamp(
          100.0,
          140.0,
        ); // Slightly wider
        final double titleFontSize = (maxWidth * 0.038).clamp(
          14.0,
          18.0,
        ); // Reduced
        final double itemFontSize = (maxWidth * 0.028).clamp(
          10.0,
          13.0,
        ); // Reduced
        final double padding = (maxWidth * 0.02).clamp(8.0, 12.0); // Reduced

        return SizedBox(
          height: sheetHeight,
          child: Container(
            padding: EdgeInsets.all(padding),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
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
                // Title with safe constraints
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: maxWidth - (padding * 2),
                  ),
                  child: Text(
                    showPhotos ? 'Photos' : 'Documents',
                    style: TextStyle(
                      fontSize: titleFontSize,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(height: 12), // Reduced spacing
                // Main content with expanded to prevent overflow
                Expanded(
                  child: Scrollbar(
                    thumbVisibility: false,
                    controller: scrollController,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      controller: scrollController,
                      itemCount: urls.length,
                      itemBuilder: (context, index) {
                        final url = urls[index];
                        final isImage = _isImageUrl(url);
                        final isHttpHttps = _isHttpOrHttpsUrl(url);
                        final isSecure = _isHttpsUrl(url);
                        final fileName = _getFileNameFromUrl(url);
                        final urlTypeIndicator = _getUrlTypeIndicator(url);

                        return Container(
                          margin: const EdgeInsets.symmetric(horizontal: 4.0),
                          child: Card(
                            elevation: 0,
                            color: Theme.of(
                              context,
                            ).colorScheme.surfaceContainer,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8.0),
                              side: BorderSide(
                                color: Theme.of(
                                  context,
                                ).colorScheme.surfaceContainerHighest,
                                width: 1,
                              ),
                            ),
                            child: InkWell(
                              onTap: () => _launchUrl(url, context),
                              child: Container(
                                width: cardWidth,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8, // Reduced
                                  vertical: 8, // Reduced
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    // Icon/Image container with fixed size
                                    SizedBox(
                                      width: iconSize,
                                      height: iconSize,
                                      child: Stack(
                                        alignment: Alignment.center,
                                        children: [
                                          if (isImage &&
                                              isHttpHttps &&
                                              isSecure)
                                            // Show image preview only for secure HTTPS image URLs
                                            ClipRRect(
                                              borderRadius:
                                                  BorderRadius.circular(4.0),
                                              child: CachedNetworkImage(
                                                imageUrl: url,
                                                width: iconSize,
                                                height: iconSize,
                                                fit: BoxFit.cover,
                                                placeholder: (context, url) =>
                                                    Container(
                                                      width: iconSize,
                                                      height: iconSize,
                                                      color: Colors.grey[200],
                                                      child: const Center(
                                                        child:
                                                            CircularProgressIndicator(
                                                              strokeWidth: 2,
                                                            ),
                                                      ),
                                                    ),
                                                errorWidget:
                                                    (
                                                      context,
                                                      url,
                                                      error,
                                                    ) => Container(
                                                      width: iconSize,
                                                      height: iconSize,
                                                      color: Colors.grey[200],
                                                      child: Icon(
                                                        Icons.broken_image,
                                                        size: iconSize * 0.5,
                                                        color: Colors.grey[500],
                                                      ),
                                                    ),
                                              ),
                                            )
                                          else
                                            // Show placeholder icon
                                            Icon(
                                              isImage
                                                  ? Icons.image
                                                  : Icons.insert_drive_file,
                                              size:
                                                  iconSize *
                                                  0.8, // Reduced from full size
                                              color: Colors.grey[700],
                                            ),
                                          // Security/Type indicator
                                          Positioned(
                                            top: 0,
                                            right: 0,
                                            child: Container(
                                              padding: const EdgeInsets.all(
                                                1.5,
                                              ),
                                              decoration: BoxDecoration(
                                                color: _getIndicatorColor(url),
                                                borderRadius:
                                                    BorderRadius.circular(3),
                                              ),
                                              child: Icon(
                                                _getIndicatorIcon(url),
                                                size:
                                                    iconSize *
                                                    0.15, // Very small
                                                color: Colors.white,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(
                                      height: 4,
                                    ), // Reduced spacing
                                    // File name with safe constraints
                                    ConstrainedBox(
                                      constraints: BoxConstraints(
                                        maxWidth:
                                            cardWidth -
                                            16, // Account for padding
                                      ),
                                      child: Text(
                                        fileName,
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          fontSize: itemFontSize,
                                          fontWeight: FontWeight.w500,
                                          height: 1.2, // Tighter line height
                                        ),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    // URL type indicator
                                    ConstrainedBox(
                                      constraints: BoxConstraints(
                                        maxWidth: cardWidth - 16,
                                      ),
                                      child: Text(
                                        urlTypeIndicator,
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          fontSize:
                                              itemFontSize * 0.7, // Smaller
                                          color: Colors.grey[600],
                                          height: 1.2,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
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

  String _getFileNameFromUrl(String url) {
    try {
      final uri = Uri.tryParse(url);
      if (uri != null) {
        final pathSegments = uri.pathSegments;
        if (pathSegments.isNotEmpty) {
          final fileName = pathSegments.last;
          // Remove query parameters if they exist
          return fileName.split('?').first;
        }
      }
    } catch (e) {
      // If parsing fails, continue with fallback
    }

    // Fallback: extract filename from URL
    final match = RegExp(r'/([^/?]+)\.[a-zA-Z0-9]+($|\?)').firstMatch(url);
    if (match != null && match.groupCount >= 1) {
      final name = match.group(1)!;
      // Truncate long names
      return name.length > 15 ? '${name.substring(0, 12)}...' : name;
    }

    // For non-HTTP URLs, show the scheme
    final schemeMatch = RegExp(r'^([a-zA-Z]+)://').firstMatch(url);
    if (schemeMatch != null) {
      return '${schemeMatch.group(1)} file';
    }

    // Ultimate fallback with truncation
    final displayUrl = url.length > 20 ? '${url.substring(0, 17)}...' : url;
    return displayUrl;
  }

  String _getUrlTypeIndicator(String url) {
    if (url.toLowerCase().startsWith('https://')) {
      return 'Secure';
    } else if (url.toLowerCase().startsWith('http://')) {
      return 'Insecure';
    } else if (url.toLowerCase().startsWith('s3://')) {
      return 'S3';
    } else if (url.toLowerCase().startsWith('file://')) {
      return 'Local';
    } else if (url.contains('://')) {
      final schemeMatch = RegExp(r'^([a-zA-Z]+)://').firstMatch(url);
      if (schemeMatch != null) {
        final scheme = schemeMatch.group(1)!;
        return scheme.length > 6 ? '${scheme.substring(0, 5)}..' : scheme;
      }
    }

    return 'Unknown';
  }

  Color _getIndicatorColor(String url) {
    if (url.toLowerCase().startsWith('https://')) {
      return Colors.green;
    } else if (url.toLowerCase().startsWith('http://')) {
      return Colors.orange;
    } else if (url.toLowerCase().startsWith('s3://')) {
      return Colors.blueGrey;
    } else if (url.toLowerCase().startsWith('file://')) {
      return Colors.blue;
    }
    return Colors.grey;
  }

  IconData _getIndicatorIcon(String url) {
    if (url.toLowerCase().startsWith('https://')) {
      return Icons.lock;
    } else if (url.toLowerCase().startsWith('http://')) {
      return Icons.warning;
    } else if (url.toLowerCase().startsWith('s3://')) {
      return Icons.storage;
    } else if (url.toLowerCase().startsWith('file://')) {
      return Icons.folder;
    }
    return Icons.link;
  }
}

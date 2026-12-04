
import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../repositories/media_repository.dart';

class PlantImage extends StatefulWidget {
  final String url;
  final double size;

  const PlantImage({
    super.key,
    required this.url,
    this.size = 64,
  });

  @override
  State<PlantImage> createState() => _PlantImageState();
}

class _PlantImageState extends State<PlantImage> {
  late Future<String> _displayUrl;

  @override
  void initState() {
    super.initState();
    _loadUrl();
  }

  @override
  void didUpdateWidget(covariant PlantImage oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.url != widget.url) {
      _loadUrl();
    }
  }

  void _loadUrl() {
    _displayUrl = MediaRepository.instance
        .getDisplayUrl(widget.url);
  }

  Widget _placeholder() {
    return Container(
      width: widget.size,
      height: widget.size,
      decoration: BoxDecoration(
        color: AppTheme.lightGreen,
        borderRadius: BorderRadius.circular(14),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Image.asset(
          'assets/images/plant.png',
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => const Icon(
            Icons.local_florist,
            color: AppTheme.primary,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.url.trim().isEmpty) {
      return _placeholder();
    }

    return FutureBuilder<String>(
      future: _displayUrl,
      builder: (context, snapshot) {
        if (snapshot.connectionState ==
            ConnectionState.waiting) {
          return SizedBox(
            width: widget.size,
            height: widget.size,
            child: const Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        if (snapshot.hasError || !snapshot.hasData) {
          return _placeholder();
        }

        final url = snapshot.data!;
        final uri = Uri.tryParse(url);

        if (uri == null || uri.scheme != 'https') {
          return _placeholder();
        }

        return ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: Image.network(
            url,
            width: widget.size,
            height: widget.size,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => _placeholder(),
          ),
        );
      },
    );
  }
}

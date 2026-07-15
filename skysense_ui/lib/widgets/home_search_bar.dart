import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skysense_ai/theme/colors/app_colors.dart';
import 'package:skysense_ai/theme/radius/app_radius.dart';
import 'package:skysense_ai/theme/spacing/app_spacing.dart';
import 'package:skysense_ai/theme/shadows/app_shadows.dart';
import '../providers/app_state_providers.dart';
import '../providers/weather_provider.dart';
import '../models/location_model.dart';

class HomeSearchBar extends ConsumerStatefulWidget {
  const HomeSearchBar({super.key});

  @override
  ConsumerState<HomeSearchBar> createState() => _HomeSearchBarState();
}

class _HomeSearchBarState extends ConsumerState<HomeSearchBar> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  final LayerLink _layerLink = LayerLink();

  List<LocationModel> _suggestions = [];
  bool _isSearching = false;
  bool _isSelecting = false; // guard to prevent listener re-triggering
  Timer? _debounceTimer;
  OverlayEntry? _overlayEntry;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onSearchChanged);
    _focusNode.addListener(_onFocusChanged);
  }

  @override
  void dispose() {
    _removeOverlay();
    _debounceTimer?.cancel();
    _controller.removeListener(_onSearchChanged);
    _focusNode.removeListener(_onFocusChanged);
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  // ── Search Logic ──────────────────────────────────────────────────────────

  void _onSearchChanged() {
    // Skip if we're programmatically setting text during selection
    if (_isSelecting) return;

    final query = _controller.text.trim();

    _debounceTimer?.cancel();

    if (query.length < 3) {
      _suggestions = [];
      _isSearching = false;
      _removeOverlay();
      return;
    }

    _isSearching = true;
    _showOverlay(); // show loading state immediately

    _debounceTimer = Timer(const Duration(milliseconds: 400), () {
      _fetchSuggestions(query);
    });
  }

  Future<void> _fetchSuggestions(String query) async {
    try {
      final results = await ref.read(searchResultsProvider(query).future);
      // Prioritize Indian locations
      results.sort((a, b) {
        if (a.country == 'India' && b.country != 'India') return -1;
        if (a.country != 'India' && b.country == 'India') return 1;
        return 0;
      });
      if (mounted && _controller.text.trim() == query) {
        _suggestions = results;
        _isSearching = false;
        _showOverlay(); // rebuild overlay with results
      }
    } catch (e) {
      if (mounted) {
        _suggestions = [];
        _isSearching = false;
        _showOverlay();
      }
    }
  }

  void _onFocusChanged() {
    if (!_focusNode.hasFocus) {
      // Small delay so onTap on suggestion fires before overlay removal
      Future.delayed(const Duration(milliseconds: 150), () {
        if (mounted && !_focusNode.hasFocus) {
          _removeOverlay();
        }
      });
    }
  }

  void _selectLocation(LocationModel location) {
    _isSelecting = true; // prevent _onSearchChanged from re-triggering
    _debounceTimer?.cancel();
    _removeOverlay();
    _controller.text = location.displayName;
    _suggestions = [];
    _isSearching = false;
    _focusNode.unfocus();
    _isSelecting = false;
    // Fetch weather for selected location
    ref.read(weatherProvider.notifier).fetchWeatherData(location.query);
  }

  // ── Overlay Management ────────────────────────────────────────────────────

  void _showOverlay() {
    _removeOverlay();

    // Only show overlay if there is content to display
    if (_suggestions.isEmpty && !_isSearching) return;

    final overlay = Overlay.of(context);
    _overlayEntry = OverlayEntry(builder: (context) => _buildOverlay());
    overlay.insert(_overlayEntry!);
  }

  void _removeOverlay() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }

  Widget _buildOverlay() {
    // Calculate the width to match the search bar
    final renderBox = context.findRenderObject() as RenderBox?;
    final width = renderBox?.size.width ?? 300;

    return Positioned(
      width: width,
      child: CompositedTransformFollower(
        link: _layerLink,
        showWhenUnlinked: false,
        offset: const Offset(0, 58), // below the search bar
        child: Material(
          color: Colors.transparent,
          elevation: 0,
          child: TapRegion(
            onTapOutside: (_) {
              _removeOverlay();
              _focusNode.unfocus();
            },
            child: ClipRRect(
              borderRadius: AppRadius.card,
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                child: Container(
                  constraints: const BoxConstraints(maxHeight: 280),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.95),
                    borderRadius: AppRadius.card,
                    border: Border.all(
                      color: const Color(0x1F000000),
                      width: 1,
                    ),
                    boxShadow: AppShadows.soft,
                  ),
                  child: _buildSuggestionContent(),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSuggestionContent() {
    if (_isSearching) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 20),
        child: Center(
          child: SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              color: AppColors.primaryBlue,
            ),
          ),
        ),
      );
    }

    if (_suggestions.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off_rounded,
                color: AppColors.textSecondary.withValues(alpha: 0.5), size: 18),
            const SizedBox(width: 8),
            const Text(
              'No matching locations found.',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      padding: const EdgeInsets.symmetric(vertical: 4),
      itemCount: _suggestions.length,
      separatorBuilder: (_, _) => Divider(
        color: Colors.black.withValues(alpha: 0.05),
        height: 1,
        indent: 16,
        endIndent: 16,
      ),
      itemBuilder: (context, index) {
        final location = _suggestions[index];
        return Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => _selectLocation(location),
            hoverColor: Colors.black.withValues(alpha: 0.04),
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Row(
                children: [
                  Icon(
                    Icons.location_on_outlined,
                    color: AppColors.textSecondary.withValues(alpha: 0.5),
                    size: 18,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          location.name,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${location.region}, ${location.country}',
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.north_west_rounded,
                    color: AppColors.textMuted.withValues(alpha: 0.3),
                    size: 14,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return CompositedTransformTarget(
      link: _layerLink,
      child: ClipRRect(
        borderRadius: AppRadius.cardLarge,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.85),
              borderRadius: AppRadius.cardLarge,
              border: Border.all(
                color: const Color(0x1F000000),
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.03),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                const Icon(Icons.search, color: AppColors.primaryBlue),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: TextField(
                    controller: _controller,
                    focusNode: _focusNode,
                    style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 14,
                        fontWeight: FontWeight.w500),
                    decoration: const InputDecoration(
                      hintText: 'Search any city worldwide...',
                      hintStyle: TextStyle(color: AppColors.textMuted),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(vertical: 14),
                    ),
                    onSubmitted: (val) {
                      final query = val.trim();
                      if (query.isEmpty) return;
                      // If suggestions exist, select the first one
                      if (_suggestions.isNotEmpty) {
                        _selectLocation(_suggestions.first);
                      } else {
                        // No suggestions — fetch weather directly for typed text
                        _removeOverlay();
                        _focusNode.unfocus();
                        ref.read(weatherProvider.notifier).fetchWeatherData(query);
                      }
                    },
                  ),
                ),
                if (_isSearching)
                  const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.primaryBlue,
                    ),
                  )
                else
                  IconButton(
                    icon: const Icon(Icons.gps_fixed,
                        color: AppColors.primaryBlue, size: 20),
                    tooltip: 'Current Location',
                    onPressed: () {
                      _controller.clear();
                      _removeOverlay();
                      _suggestions = [];
                      _focusNode.unfocus();
                      ref
                          .read(weatherProvider.notifier)
                          .fetchWeatherForCurrentLocation();
                    },
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

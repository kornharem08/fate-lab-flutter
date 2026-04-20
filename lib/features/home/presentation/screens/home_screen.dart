import 'package:flutter/material.dart';
import 'package:modern_divination_hub/features/home/domain/models/bazi_profile.dart';
import 'package:modern_divination_hub/features/home/domain/models/menu_feature.dart';
import 'package:modern_divination_hub/features/home/presentation/viewmodels/home_view_model.dart';
import 'package:modern_divination_hub/features/home/presentation/widgets/bazi_first_time_modal.dart';
import 'package:modern_divination_hub/features/home/presentation/widgets/community_section.dart';
import 'package:modern_divination_hub/features/home/presentation/widgets/home_footer_nav_bar.dart';
import 'package:modern_divination_hub/features/home/presentation/widgets/menu_card_grid.dart';
import 'package:modern_divination_hub/features/home/presentation/screens/profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.viewModel,
    required this.displayName,
    required this.email,
    required this.onSignOutRequested,
  });

  final HomeViewModel viewModel;
  final String displayName;
  final String email;
  final Future<void> Function() onSignOutRequested;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedTabIndex = 0;

  Future<void> _onCardTap(MenuFeature feature) async {
    if (!widget.viewModel.shouldShowFirstTimeBaziModal(feature)) {
      return;
    }

    final profile = await Navigator.of(context).push(
      MaterialPageRoute<BaziProfile?>(
        builder: (context) => BaziFirstTimeModal(viewModel: widget.viewModel),
        fullscreenDialog: true,
      ),
    );

    if (profile != null) {
      await widget.viewModel.saveBaziProfile(profile);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: HomeFooterNavBar(
        selectedIndex: _selectedTabIndex,
        onDestinationSelected: (index) {
          setState(() {
            _selectedTabIndex = index;
          });
        },
      ),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: widget.viewModel,
          builder: (context, child) {
            final state = widget.viewModel.state;

            if (state.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state.errorMessage != null) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(state.errorMessage!),
                ),
              );
            }

            final content = state.content;
            if (content == null) {
              return const Center(child: Text('No content available'));
            }

            return LayoutBuilder(
              builder: (context, constraints) {
                final pageWidth = constraints.maxWidth.clamp(320.0, 560.0);
                final useSingleColumnCards = pageWidth < 360;

                return Align(
                  alignment: Alignment.topCenter,
                  child: _selectedTabIndex == 0
                      ? SingleChildScrollView(
                          padding: const EdgeInsets.fromLTRB(24, 44, 24, 24),
                          child: ConstrainedBox(
                            constraints: BoxConstraints(maxWidth: pageWidth),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                MenuCardGrid(
                                  cards: content.menuFeatures,
                                  useSingleColumn: useSingleColumnCards,
                                  onCardTap: _onCardTap,
                                ),
                                const SizedBox(height: 48),
                                CommunitySection(articles: content.articles),
                              ],
                            ),
                          ),
                        )
                      : SingleChildScrollView(
                          padding: const EdgeInsets.fromLTRB(24, 44, 24, 24),
                          child: ConstrainedBox(
                            constraints: BoxConstraints(maxWidth: pageWidth),
                            child: ProfileScreen(
                              displayName: widget.displayName,
                              email: widget.email,
                              birthDateText: '15 สิงหาคม 2535',
                              birthTimeText: '14:45 (BKK)',
                              birthPlaceText: 'กรุงเทพฯ, ประเทศไทย',
                              onSignOut: widget.onSignOutRequested,
                            ),
                          ),
                        ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

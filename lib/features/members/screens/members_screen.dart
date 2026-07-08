import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../providers/member_provider.dart';
import '../widgets/member_list_tile.dart';
import '../../../models/member_model.dart';

class MembersScreen extends ConsumerStatefulWidget {
  const MembersScreen({super.key});

  @override
  ConsumerState<MembersScreen> createState() => _MembersScreenState();
}

class _MembersScreenState extends ConsumerState<MembersScreen> {
  final _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final membersAsync = ref.watch(messMembersProvider);

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: colors.bg,
        appBar: AppBar(
          title: const Text('Residents Manager'),
          backgroundColor: colors.bg,
          foregroundColor: colors.text,
          elevation: 0,
          bottom: TabBar(
            labelColor: colors.yellowDark,
            unselectedLabelColor: colors.text3,
            indicatorColor: colors.yellow,
            tabs: const [
              Tab(text: 'Active'),
              Tab(text: 'Inactive'),
            ],
          ),
        ),
        body: Column(
          children: [
            // Search Bar
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 16.0,
                vertical: 12.0,
              ),
              child: TextField(
                controller: _searchController,
                onChanged: (value) {
                  setState(() {
                    _searchQuery = value.toLowerCase().trim();
                  });
                },
                decoration: InputDecoration(
                  hintText: 'Search by name or phone...',
                  prefixIcon: Icon(Icons.search, color: colors.text3),
                  filled: true,
                  fillColor: colors.card,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(color: colors.cardBorder),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(color: colors.cardBorder),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(color: colors.yellow),
                  ),
                ),
              ),
            ),

            Expanded(
              child: membersAsync.when(
                data: (membersList) {
                  // Filter out owner role (only show members)
                  final residents = membersList
                      .where((m) => m.role == 'member')
                      .toList();

                  // Apply search filter
                  final filteredResidents = residents.where((m) {
                    final matchName = m.name.toLowerCase().contains(
                      _searchQuery,
                    );
                    final matchPhone = m.phone.contains(_searchQuery);
                    return matchName || matchPhone;
                  }).toList();

                  final activeResidents = filteredResidents
                      .where((m) => m.isActive)
                      .toList();
                  final inactiveResidents = filteredResidents
                      .where((m) => !m.isActive)
                      .toList();

                  return TabBarView(
                    children: [
                      // Active Tab
                      _buildMembersList(context, activeResidents),

                      // Inactive Tab
                      _buildMembersList(context, inactiveResidents),
                    ],
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (err, _) => Center(child: Text('Error: $err')),
              ),
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton(
          backgroundColor: colors.yellow,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          onPressed: () => context.go('/owner/add-member'),
          child: const Icon(Icons.person_add),
        ),
      ),
    );
  }

  Widget _buildMembersList(BuildContext context, List<MemberModel> list) {
    final colors = context.colors;

    if (list.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('👥', style: TextStyle(fontSize: 48)),
            const SizedBox(height: 12),
            Text(
              'No residents found.',
              style: AppTextStyles.bodyMedium(context, color: colors.text3),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      itemCount: list.length,
      itemBuilder: (context, index) {
        final member = list[index];
        return MemberListTile(
          member: member,
          onTap: () => context.go('/owner/member/${member.id}'),
        );
      },
    );
  }
}

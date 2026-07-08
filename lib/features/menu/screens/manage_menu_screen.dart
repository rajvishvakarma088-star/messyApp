import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/utils/date_utils.dart';
import '../../../models/menu_model.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/menu_provider.dart';

class ManageMenuScreen extends ConsumerStatefulWidget {
  const ManageMenuScreen({super.key});

  @override
  ConsumerState<ManageMenuScreen> createState() => _ManageMenuScreenState();
}

class _ManageMenuScreenState extends ConsumerState<ManageMenuScreen> {
  final _morningController = TextEditingController();
  final _eveningController = TextEditingController();
  final _morningLabelController = TextEditingController();
  final _eveningLabelController = TextEditingController();

  late List<DateTime> _upcomingDates;
  late DateTime _selectedDate;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // Today + next 6 days
    _upcomingDates = List.generate(
      7,
      (index) => DateTime.now().add(Duration(days: index)),
    );
    _selectedDate = _upcomingDates.first;
    _loadMenuForSelectedDate();
  }

  @override
  void dispose() {
    _morningController.dispose();
    _eveningController.dispose();
    _morningLabelController.dispose();
    _eveningLabelController.dispose();
    super.dispose();
  }

  void _loadMenuForSelectedDate() async {
    final userProfile = ref.read(userProfileProvider).value;
    if (userProfile == null || userProfile.messId.isEmpty) return;

    final dateStr = AppDateUtils.formatDateForDb(_selectedDate);
    final menuService = ref.read(menuServiceProvider);

    setState(() => _isLoading = true);

    try {
      final menu = await menuService.getMenuForDate(
        userProfile.messId,
        dateStr,
      );
      if (menu != null) {
        _morningController.text = menu.morningItems.join(', ');
        _eveningController.text = menu.eveningItems.join(', ');
        _morningLabelController.text = menu.morningLabel;
        _eveningLabelController.text = menu.eveningLabel;
      } else {
        _clearForm();
      }
    } catch (_) {
      _clearForm();
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _clearForm() {
    _morningController.clear();
    _eveningController.clear();
    _morningLabelController.clear();
    _eveningLabelController.clear();
  }

  void _copyYesterdayMenu() async {
    final userProfile = ref.read(userProfileProvider).value;
    if (userProfile == null || userProfile.messId.isEmpty) return;

    final yesterday = _selectedDate.subtract(const Duration(days: 1));
    final yesterdayStr = AppDateUtils.formatDateForDb(yesterday);
    final menuService = ref.read(menuServiceProvider);

    setState(() => _isLoading = true);

    try {
      final menu = await menuService.getMenuForDate(
        userProfile.messId,
        yesterdayStr,
      );
      if (menu != null) {
        _morningController.text = menu.morningItems.join(', ');
        _eveningController.text = menu.eveningItems.join(', ');
        _morningLabelController.text = menu.morningLabel;
        _eveningLabelController.text = menu.eveningLabel;
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Copied yesterday's menu!"),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Yesterday's menu wasn't found."),
            backgroundColor: Colors.orange,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Failed to copy: $e"),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _saveMenu() async {
    final userProfile = ref.read(userProfileProvider).value;
    if (userProfile == null || userProfile.messId.isEmpty) return;

    setState(() => _isLoading = true);

    final dateStr = AppDateUtils.formatDateForDb(_selectedDate);
    final morningList = _morningController.text
        .split(',')
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();
    final eveningList = _eveningController.text
        .split(',')
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();

    final menu = MenuModel(
      date: dateStr,
      morningItems: morningList,
      eveningItems: eveningList,
      morningLabel: _morningLabelController.text.trim(),
      eveningLabel: _eveningLabelController.text.trim(),
      eveningTime: '8:00 PM',
      createdBy: userProfile.uid,
    );

    try {
      final menuService = ref.read(menuServiceProvider);
      await menuService.updateMenu(userProfile.messId, menu);
      ref.invalidate(weeklyMenuProvider);
      ref.invalidate(todayMenuProvider);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Menu saved successfully!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to save menu: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Scaffold(
      backgroundColor: colors.bg,
      appBar: AppBar(
        title: const Text('Manage Menu'),
        backgroundColor: colors.bg,
        foregroundColor: colors.text,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Select Date to Edit',
              style: AppTextStyles.caption(
                context,
                color: colors.text2,
              ).copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),

            // Horizontal list of upcoming edit targets
            SizedBox(
              height: 52,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: _upcomingDates.length,
                itemBuilder: (context, index) {
                  final date = _upcomingDates[index];
                  final isSelected =
                      date.day == _selectedDate.day &&
                      date.month == _selectedDate.month;

                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedDate = date;
                      });
                      _loadMenuForSelectedDate();
                    },
                    child: Container(
                      margin: const EdgeInsets.only(right: 8),
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: isSelected ? colors.yellow : colors.card,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected ? colors.yellow : colors.cardBorder,
                        ),
                        boxShadow: colors.shadowSm,
                      ),
                      child: Text(
                        DateFormat('EEE, d MMM').format(date),
                        style: AppTextStyles.caption(
                          context,
                          color: isSelected ? colors.bg : colors.text,
                        ).copyWith(fontWeight: FontWeight.bold),
                      ),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Meal Configuration',
                  style: AppTextStyles.headingSmall(
                    context,
                    color: colors.text,
                  ),
                ),
                TextButton.icon(
                  onPressed: _copyYesterdayMenu,
                  icon: const Icon(Icons.copy, size: 16),
                  label: const Text('Copy Yesterday'),
                  style: TextButton.styleFrom(
                    foregroundColor: colors.yellowDark,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),
            if (_isLoading)
              const Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 40.0),
                  child: CircularProgressIndicator(),
                ),
              )
            else
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: colors.card,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: colors.cardBorder),
                  boxShadow: colors.shadow,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Breakfast (Morning)',
                      style: AppTextStyles.bodyLarge(
                        context,
                        color: colors.yellowDark,
                      ),
                    ),
                    const SizedBox(height: 12),
                    AppTextField(
                      label: 'Meal Label (Headline)',
                      hintText: 'e.g., Poha + Chai',
                      controller: _morningLabelController,
                    ),
                    const SizedBox(height: 12),
                    AppTextField(
                      label: 'Items List (Comma-separated)',
                      hintText: 'e.g., Poha, Lemon, Tea',
                      controller: _morningController,
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 18.0),
                      child: Divider(height: 1),
                    ),
                    Text(
                      'Dinner (Evening)',
                      style: AppTextStyles.bodyLarge(
                        context,
                        color: colors.yellowDark,
                      ),
                    ),
                    const SizedBox(height: 12),
                    AppTextField(
                      label: 'Meal Label (Headline)',
                      hintText: 'e.g., Dal Makhani',
                      controller: _eveningLabelController,
                    ),
                    const SizedBox(height: 12),
                    AppTextField(
                      label: 'Items List (Comma-separated)',
                      hintText: 'e.g., Dal Makhani, Roti, Rice',
                      controller: _eveningController,
                    ),
                    const SizedBox(height: 24),
                    AppButton(
                      text: 'Save Menu Configuration',
                      onPressed: _saveMenu,
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

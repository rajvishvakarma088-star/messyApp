import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/utils/date_utils.dart';
import '../../../core/utils/validators.dart';

class LeaveRequestForm extends StatefulWidget {
  final int remainingLeaves;
  final Function(DateTime from, DateTime to, String type, String reason) onSubmit;

  const LeaveRequestForm({
    super.key,
    required this.remainingLeaves,
    required this.onSubmit,
  });

  @override
  State<LeaveRequestForm> createState() => _LeaveRequestFormState();
}

class _LeaveRequestFormState extends State<LeaveRequestForm> {
  final _formKey = GlobalKey<FormState>();
  final _reasonController = TextEditingController();
  
  DateTime _fromDate = DateTime.now();
  DateTime _toDate = DateTime.now();
  String _leaveType = 'both'; // "both" | "morning" | "evening"
  bool _isLoading = false;

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  int get _daysCount => _toDate.difference(_fromDate).inDays + 1;

  void _selectDate(BuildContext context, bool isFrom) async {
    final colors = context.colors;
    final initialDate = isFrom ? _fromDate : _toDate;

    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime.now().subtract(const Duration(days: 30)),
      lastDate: DateTime.now().add(const Duration(days: 90)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: colors.yellow,
              onPrimary: Colors.white,
              onSurface: colors.text,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        if (isFrom) {
          _fromDate = picked;
          // Ensure toDate is at or after fromDate
          if (_toDate.isBefore(_fromDate)) {
            _toDate = _fromDate;
          }
        } else {
          _toDate = picked;
          // Ensure fromDate is at or before toDate
          if (_fromDate.isAfter(_toDate)) {
            _fromDate = _toDate;
          }
        }
      });
    }
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    
    if (widget.remainingLeaves <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No remaining leaves left for this month.'), backgroundColor: Colors.orange),
      );
      return;
    }

    if (_daysCount > widget.remainingLeaves) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Leave days ($_daysCount) exceed remaining balance (${widget.remainingLeaves}).'), backgroundColor: Colors.orange),
      );
      return;
    }

    setState(() => _isLoading = true);
    widget.onSubmit(_fromDate, _toDate, _leaveType, _reasonController.text.trim());
    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colors.cardBorder),
        boxShadow: colors.shadow,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Apply for Leave 🏖️',
              style: AppTextStyles.headingSmall(context, color: colors.text),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => _selectDate(context, true),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      decoration: BoxDecoration(
                        border: Border.all(color: colors.cardBorder),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('From Date', style: AppTextStyles.caption(context, color: colors.text3)),
                          const SizedBox(height: 4),
                          Text(
                            DateFormat('dd MMM yyyy').format(_fromDate),
                            style: AppTextStyles.bodyLarge(context, color: colors.text),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: GestureDetector(
                    onTap: () => _selectDate(context, false),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      decoration: BoxDecoration(
                        border: Border.all(color: colors.cardBorder),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('To Date', style: AppTextStyles.caption(context, color: colors.text3)),
                          const SizedBox(height: 4),
                          Text(
                            DateFormat('dd MMM yyyy').format(_toDate),
                            style: AppTextStyles.bodyLarge(context, color: colors.text),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Duration: $_daysCount Day${_daysCount > 1 ? 's' : ''}',
              style: AppTextStyles.caption(context, color: colors.yellowDark).copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Meal Type to Skip',
              style: AppTextStyles.caption(context, color: colors.text2).copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                _buildTypeButton('both', 'Both Meals'),
                const SizedBox(width: 8),
                _buildTypeButton('morning', 'Morning'),
                const SizedBox(width: 8),
                _buildTypeButton('evening', 'Evening'),
              ],
            ),
            const SizedBox(height: 16),
            AppTextField(
              label: 'Reason for Leave',
              hintText: 'e.g., Going home for festival',
              controller: _reasonController,
              validator: (val) => Validators.validateRequired(val, 'Reason'),
            ),
            const SizedBox(height: 24),
            AppButton(
              text: 'Apply Leave — $_daysCount Days',
              isLoading: _isLoading,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTypeButton(String value, String label) {
    final colors = context.colors;
    final isSelected = _leaveType == value;

    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _leaveType = value),
        child: Container(
          height: 40,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isSelected ? colors.yellowLight : colors.card,
            border: Border.all(
              color: isSelected ? colors.yellow : colors.cardBorder,
              width: 1.5,
            ),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            label,
            style: AppTextStyles.caption(context, color: isSelected ? colors.yellowDark : colors.text2).copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
}

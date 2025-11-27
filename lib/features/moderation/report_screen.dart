import 'package:flutter/material.dart';
import '../../common/repositories/report_repository.dart';
import '../../features/auth/auth_state.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';

class ReportScreen extends StatefulWidget {
  final ReportTargetType targetType;
  final String targetId;

  const ReportScreen({
    super.key,
    required this.targetType,
    required this.targetId,
  });

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  ReportType? _selectedType;
  final _reasonController = TextEditingController();

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  void _submitReport() {
    if (_selectedType == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a reason')),
      );
      return;
    }

    final currentUser = AuthState.instance.currentUser;
    if (currentUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please log in to report')),
      );
      return;
    }

    final report = Report(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      type: _selectedType!,
      targetType: widget.targetType,
      targetId: widget.targetId,
      reporterId: currentUser.id,
      reason: _reasonController.text.trim().isEmpty ? null : _reasonController.text.trim(),
      createdAt: DateTime.now(),
    );

    ReportRepository.instance.addReport(report);
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Report submitted. Thank you!')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Report'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.large),
        children: [
          Text(
            'Why are you reporting this?',
            style: AppTextStyles.title(context),
          ),
          const SizedBox(height: AppSpacing.large),
          RadioListTile<ReportType>(
            title: const Text('Spam'),
            value: ReportType.spam,
            groupValue: _selectedType,
            onChanged: (value) {
              setState(() {
                _selectedType = value;
              });
            },
          ),
          RadioListTile<ReportType>(
            title: const Text('Harassment'),
            value: ReportType.harassment,
            groupValue: _selectedType,
            onChanged: (value) {
              setState(() {
                _selectedType = value;
              });
            },
          ),
          RadioListTile<ReportType>(
            title: const Text('Inappropriate content'),
            value: ReportType.inappropriate,
            groupValue: _selectedType,
            onChanged: (value) {
              setState(() {
                _selectedType = value;
              });
            },
          ),
          RadioListTile<ReportType>(
            title: const Text('Fake information'),
            value: ReportType.fake,
            groupValue: _selectedType,
            onChanged: (value) {
              setState(() {
                _selectedType = value;
              });
            },
          ),
          RadioListTile<ReportType>(
            title: const Text('Other'),
            value: ReportType.other,
            groupValue: _selectedType,
            onChanged: (value) {
              setState(() {
                _selectedType = value;
              });
            },
          ),
          const SizedBox(height: AppSpacing.xl),
          TextField(
            controller: _reasonController,
            decoration: const InputDecoration(
              labelText: 'Additional details (optional)',
              border: OutlineInputBorder(),
            ),
            maxLines: 3,
          ),
          const SizedBox(height: AppSpacing.xxl),
          FilledButton(
            onPressed: _submitReport,
            child: const Text('Submit Report'),
          ),
        ],
      ),
    );
  }
}


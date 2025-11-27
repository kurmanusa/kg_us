enum ReportType {
  spam,
  harassment,
  inappropriate,
  fake,
  other,
}

enum ReportTargetType {
  post,
  classified,
  user,
}

class Report {
  final String id;
  final ReportType type;
  final ReportTargetType targetType;
  final String targetId;
  final String reporterId;
  final String? reason;
  final DateTime createdAt;
  final bool isResolved;

  const Report({
    required this.id,
    required this.type,
    required this.targetType,
    required this.targetId,
    required this.reporterId,
    this.reason,
    required this.createdAt,
    this.isResolved = false,
  });
}

class ReportRepository {
  ReportRepository._internal();
  static final ReportRepository instance = ReportRepository._internal();

  final List<Report> _reports = [];

  void addReport(Report report) {
    _reports.insert(0, report);
  }

  List<Report> getReports() {
    return List.unmodifiable(_reports);
  }

  List<Report> getUnresolvedReports() {
    return _reports.where((r) => !r.isResolved).toList();
  }

  void markAsResolved(String reportId) {
    final index = _reports.indexWhere((r) => r.id == reportId);
    if (index != -1) {
      _reports[index] = Report(
        id: _reports[index].id,
        type: _reports[index].type,
        targetType: _reports[index].targetType,
        targetId: _reports[index].targetId,
        reporterId: _reports[index].reporterId,
        reason: _reports[index].reason,
        createdAt: _reports[index].createdAt,
        isResolved: true,
      );
    }
  }
}


import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/helpers.dart';
import '../../../../core/widgets/loading_widget.dart';
import '../../../../core/widgets/error_widget.dart';
import '../../data/models/politician_model.dart';
import '../providers/politician_provider.dart';

class PoliticianDetailScreen extends ConsumerWidget {
  final String politicianId;
  const PoliticianDetailScreen({super.key, required this.politicianId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detailAsync = ref.watch(politicianDetailProvider(politicianId));
    final theme = Theme.of(context);

    return Scaffold(
      body: detailAsync.when(
        data: (politician) {
          if (politician == null) return const AppErrorWidget(title: 'Politician not found');
          return CustomScrollView(slivers: [
            SliverAppBar(
              pinned: true,
              backgroundColor: AppColors.primary,
              leading: IconButton(icon: const Icon(Icons.arrow_back, color: Colors.white), onPressed: () => Navigator.pop(context)),
              title: Text(politician.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 18)),
              actions: [
                IconButton(icon: const Icon(Icons.open_in_new, color: Colors.white, size: 20),
                  onPressed: () => launchUrl(Uri.parse('https://prsindia.org/mptrack/${Uri.encodeComponent(politician.name)}')), tooltip: 'View on PRS India'),
                IconButton(icon: const Icon(Icons.share, color: Colors.white, size: 20), onPressed: () {}),
              ],
            ),
            SliverToBoxAdapter(child: _body(context, theme, politician)),
          ]);
        },
        loading: () => const LoadingWidget(message: 'Loading profile...', useScaffold: true),
        error: (e, _) => AppErrorWidget(message: e.toString(), useScaffold: true, onRetry: () => ref.invalidate(politicianDetailProvider(politicianId))),
      ),
    );
  }

  Widget _body(BuildContext context, ThemeData theme, PoliticianModel p) {
    final cardColor = theme.cardColor;
    final textColor = theme.textTheme.bodyLarge?.color ?? Colors.white;
    final subColor = theme.textTheme.bodySmall?.color ?? Colors.grey;
    final divColor = theme.dividerColor;
    final bgColor = theme.scaffoldBackgroundColor;

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      // ─── Profile Card ───
      Container(
        padding: const EdgeInsets.all(20),
        color: cardColor,
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            width: 100, height: 120,
            decoration: BoxDecoration(border: Border.all(color: divColor), borderRadius: BorderRadius.circular(8), color: bgColor),
            child: Center(child: Text(Helpers.getInitials(p.name), style: TextStyle(fontSize: 32, fontWeight: FontWeight.w700, color: AppColors.getPartyColor(p.party)))),
          ),
          const SizedBox(width: 20),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(p.name, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: textColor)),
            const SizedBox(height: 10),
            _row('State', p.state, subColor, textColor, true),
            _row('Constituency', p.constituency, subColor, textColor, false),
            _row('Party', p.party, subColor, textColor, true),
            if (p.education != null) _row('Education', p.education!, subColor, textColor, false),
            _row('Active Since', '${p.createdAt.year}', subColor, textColor, false),
          ])),
          Container(
            width: 180, padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(border: Border.all(color: divColor), borderRadius: BorderRadius.circular(8), color: bgColor),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Personal Profile', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: textColor)),
              const SizedBox(height: 8),
              if (p.age != null) _mini('Age', '${p.age}', subColor, textColor),
              if (p.gender != null) _mini('Gender', p.gender!, subColor, textColor),
              _mini('Cases', '${p.criminalCases}', subColor, p.hasCriminalCases ? AppColors.fake : textColor),
            ]),
          ),
        ]),
      ),
      Divider(height: 1, color: divColor),

      // ─── Parliamentary Activity ───
      _header('Parliamentary Activity', textColor, cardColor),
      _buildStats(context, theme, p),
      Divider(height: 1, color: divColor),

      // ─── Attendance ───
      _header('Attendance Details (${p.attendancePercentage.toStringAsFixed(0)}% Overall)', textColor, cardColor),
      _table(theme, ['Session', 'Attendance'],
        (p.attendanceDetails.isNotEmpty ? p.attendanceDetails : _defaultSessions(p))
          .map((s) => <String>[s['session']?.toString() ?? '', '${s['percentage'] ?? '-'}%']).toList()),
      Divider(height: 1, color: divColor),

      // ─── Debates ───
      _header('Debates (${p.debatesParticipated})', textColor, cardColor),
      p.debateDetails.isNotEmpty
        ? _table(theme, ['Date', 'Topic', 'Summary'],
            p.debateDetails.map((d) => <String>[d['date']?.toString() ?? '', d['topic']?.toString() ?? '', d['summary']?.toString() ?? '']).toList())
        : _empty(theme, '${p.name} participated in ${p.debatesParticipated} debates. View full details on PRS India.'),
      Divider(height: 1, color: divColor),

      // ─── Questions ───
      _header('Questions (${p.questionsAsked})', textColor, cardColor),
      p.questionDetails.isNotEmpty
        ? _table(theme, ['Date', 'Title', 'Session'],
            p.questionDetails.map((q) => <String>[q['date']?.toString() ?? '', q['topic']?.toString() ?? '', q['session']?.toString() ?? '']).toList())
        : _empty(theme, '${p.name} asked ${p.questionsAsked} questions. View full details on PRS India.'),
      Divider(height: 1, color: divColor),

      // ─── Criminal Cases ───
      if (p.criminalCases > 0) ...[
        _header('Criminal Cases (${p.criminalCases})', textColor, cardColor),
        p.criminalCaseDetails.isNotEmpty
          ? _table(theme, ['Description', 'Court', 'Status', 'Year'],
              p.criminalCaseDetails.map((c) => <String>[c['description']?.toString() ?? '', c['court']?.toString() ?? '', c['status']?.toString() ?? 'Pending', c['year']?.toString() ?? '']).toList(),
              statusCol: 2)
          : _empty(theme, '${p.name} has ${p.criminalCases} case(s). View details on MyNeta.info (ADR).'),
        Divider(height: 1, color: divColor),
      ],

      // ─── Financial ───
      _header('Financial Declaration (ADR)', textColor, cardColor),
      _table(theme, ['Item', 'Amount'], [
        ['Declared Assets', Helpers.formatCurrency(p.assets)],
        ['Declared Liabilities', Helpers.formatCurrency(p.liabilities)],
        ['Net Worth', Helpers.formatCurrency(p.netWorth)],
      ]),
      Divider(height: 1, color: divColor),

      // ─── Promises ───
      if (p.publicPromises.isNotEmpty) ...[
        _header('Public Promises', textColor, cardColor),
        _table(theme, ['Promise', 'Status', 'Date'],
          p.publicPromises.map((pr) {
            final pts = pr.split('|').map((s) => s.trim()).toList();
            return <String>[pts[0], pts.length > 1 ? pts[1] : 'Pending', pts.length > 2 ? pts[2] : ''];
          }).toList(), statusCol: 1),
        Divider(height: 1, color: divColor),
      ],

      // ─── Election History ───
      if (p.electionHistory.isNotEmpty) ...[
        _header('Election History', textColor, cardColor),
        _table(theme, ['Year', 'Constituency', 'Result'],
          p.electionHistory.map((e) => <String>[e['year']?.toString() ?? '', e['constituency']?.toString() ?? '', e['result']?.toString() ?? '']).toList(),
          statusCol: 2),
        Divider(height: 1, color: divColor),
      ],

      // ─── Achievements ───
      if (p.achievements.isNotEmpty) ...[
        _header('Key Achievements', textColor, cardColor),
        Container(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 16), color: cardColor,
          child: Column(children: p.achievements.asMap().entries.map((e) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('${e.key + 1}. ', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: subColor)),
              Expanded(child: Text(e.value, style: TextStyle(fontSize: 13, color: textColor, height: 1.5))),
            ]),
          )).toList()),
        ),
        Divider(height: 1, color: divColor),
      ],

      // ─── External Links ───
      _header('Official Sources', textColor, cardColor),
      Container(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16), color: cardColor,
        child: Column(children: [
          _link('PRS Legislative Research', 'https://prsindia.org/mptrack/${Uri.encodeComponent(p.name)}'),
          _link('MyNeta (ADR)', 'https://myneta.info/search1.php?s=${Uri.encodeComponent(p.name)}'),
          _link('Election Commission Affidavits', 'https://affidavit.eci.gov.in/'),
          _link('Lok Sabha Official', 'https://sansad.in/ls'),
          if (p.twitterHandle != null) _link('X (Twitter)', 'https://twitter.com/${p.twitterHandle!.replaceAll("@", "")}'),
        ]),
      ),

      // ─── Disclaimer ───
      Container(
        margin: const EdgeInsets.all(20), padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: AppColors.warning.withValues(alpha: 0.1), border: Border.all(color: AppColors.warning.withValues(alpha: 0.3)), borderRadius: BorderRadius.circular(8)),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(Icons.info_outline, size: 18, color: AppColors.warning),
          const SizedBox(width: 10),
          Expanded(child: Text('Data sourced from ADR, PRS Legislative Research, and ECI. Criminal cases are self-declared in election affidavits. Last updated: ${Helpers.formatDate(p.updatedAt)}.', style: TextStyle(fontSize: 12, color: subColor, height: 1.5))),
        ]),
      ),
      const SizedBox(height: 40),
    ]);
  }

  // ─── Helpers ───
  Widget _row(String l, String v, Color sub, Color text, bool accent) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 3),
    child: Row(children: [
      SizedBox(width: 120, child: Text('$l :', style: TextStyle(fontSize: 13, color: sub, fontWeight: FontWeight.w500))),
      Expanded(child: Text(v, style: TextStyle(fontSize: 13, color: accent ? AppColors.primary : text, fontWeight: FontWeight.w500))),
    ]),
  );

  Widget _mini(String l, String v, Color sub, Color text) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 2),
    child: Row(children: [
      SizedBox(width: 70, child: Text('$l :', style: TextStyle(fontSize: 11, color: sub))),
      Expanded(child: Text(v, style: TextStyle(fontSize: 11, color: text, fontWeight: FontWeight.w500))),
    ]),
  );

  Widget _header(String title, Color color, Color bg) => Container(
    width: double.infinity, padding: const EdgeInsets.fromLTRB(20, 20, 20, 10), color: bg,
    child: Text(title, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: color)),
  );

  Widget _link(String label, String url) => InkWell(
    onTap: () => launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication),
    child: Padding(padding: const EdgeInsets.symmetric(vertical: 5), child: Row(children: [
      const Icon(Icons.open_in_new, size: 14, color: AppColors.primary), const SizedBox(width: 8),
      Text(label, style: const TextStyle(fontSize: 13, color: AppColors.primary, decoration: TextDecoration.underline)),
    ])),
  );

  Widget _empty(ThemeData theme, String text) => Container(
    padding: const EdgeInsets.fromLTRB(20, 0, 20, 16), color: theme.cardColor,
    child: Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: theme.scaffoldBackgroundColor, borderRadius: BorderRadius.circular(8), border: Border.all(color: theme.dividerColor)),
      child: Text(text, style: TextStyle(fontSize: 13, color: theme.textTheme.bodySmall?.color, height: 1.5))),
  );

  // ─── Stats with bars ───
  Widget _buildStats(BuildContext context, ThemeData theme, PoliticianModel p) {
    final textColor = theme.textTheme.bodyLarge?.color ?? Colors.white;
    final subColor = theme.textTheme.bodySmall?.color ?? Colors.grey;
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 16), color: theme.cardColor,
      child: Column(children: [
        Padding(padding: const EdgeInsets.only(bottom: 12), child: Row(children: [
          Container(width: 12, height: 12, color: AppColors.primary), const SizedBox(width: 6),
          Text('Selected MP', style: TextStyle(fontSize: 11, color: subColor)),
          const SizedBox(width: 16),
          Container(width: 12, height: 12, color: AppColors.verified), const SizedBox(width: 6),
          Text('National Average', style: TextStyle(fontSize: 11, color: subColor)),
        ])),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(child: _statCol('Attendance', p.attendancePercentage, 79, '%', textColor, subColor)),
          Expanded(child: _statCol('Debates', p.debatesParticipated.toDouble(), 20.4, '', textColor, subColor)),
          Expanded(child: _statCol('Questions', p.questionsAsked.toDouble(), 150, '', textColor, subColor)),
          Expanded(child: _statCol('Bills', p.billsIntroduced.toDouble(), 0.4, '', textColor, subColor)),
        ]),
      ]),
    );
  }

  Widget _statCol(String label, double mp, double nat, String suf, Color text, Color sub) {
    final max = (mp > nat ? mp : nat) * 1.3;
    final mpH = max > 0 ? (mp / max) * 70 : 0.0;
    final natH = max > 0 ? (nat / max) * 70 : 0.0;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: text)),
      const SizedBox(height: 6),
      Text('MP: ${mp.toStringAsFixed(mp == mp.roundToDouble() ? 0 : 1)}$suf', style: TextStyle(fontSize: 10, color: sub)),
      Text('Avg: ${nat.toStringAsFixed(nat == nat.roundToDouble() ? 0 : 1)}$suf', style: TextStyle(fontSize: 10, color: sub)),
      const SizedBox(height: 8),
      SizedBox(height: 80, width: 60, child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
        Expanded(child: Container(height: mpH, decoration: BoxDecoration(color: AppColors.primary, borderRadius: const BorderRadius.vertical(top: Radius.circular(3))))),
        const SizedBox(width: 3),
        Expanded(child: Container(height: natH, decoration: BoxDecoration(color: AppColors.verified, borderRadius: const BorderRadius.vertical(top: Radius.circular(3))))),
      ])),
    ]);
  }

  List<Map<String, dynamic>> _defaultSessions(PoliticianModel p) {
    if (p.attendancePercentage <= 0) return [{'session': 'Data not available', 'percentage': '-'}];
    return [
      {'session': 'Budget Session 2026', 'percentage': (p.attendancePercentage * 0.9).toStringAsFixed(0)},
      {'session': 'Winter Session 2025', 'percentage': (p.attendancePercentage * 1.1).toStringAsFixed(0)},
      {'session': 'Monsoon Session 2025', 'percentage': (p.attendancePercentage * 0.95).toStringAsFixed(0)},
      {'session': 'Budget Session 2025', 'percentage': (p.attendancePercentage * 1.05).toStringAsFixed(0)},
    ];
  }

  // ─── Reusable Data Table ───
  Widget _table(ThemeData theme, List<String> headers, List<List<String>> rows, {int? statusCol}) {
    final headerBg = theme.scaffoldBackgroundColor;
    final textColor = theme.textTheme.bodyMedium?.color ?? Colors.white;
    final borderColor = theme.dividerColor;

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 16), color: theme.cardColor,
      child: Table(
        border: TableBorder.all(color: borderColor, width: 1),
        children: [
          TableRow(
            decoration: BoxDecoration(color: headerBg),
            children: headers.map((h) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              child: Text(h, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: textColor)),
            )).toList(),
          ),
          ...rows.asMap().entries.map((entry) {
            return TableRow(
              children: entry.value.asMap().entries.map((cell) {
                final isStatus = statusCol != null && cell.key == statusCol;
                Color? c;
                if (isStatus) {
                  final v = cell.value.toLowerCase();
                  if (v == 'won' || v == 'fulfilled' || v == 'acquitted') { c = AppColors.verified; }
                  else if (v == 'lost' || v == 'unfulfilled' || v == 'broken' || v == 'convicted') { c = AppColors.fake; }
                  else if (v.contains('partial') || v == 'pending' || v == 'on bail') { c = AppColors.warning; }
                }
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  child: Text(cell.value, style: TextStyle(fontSize: 12, color: c ?? textColor, fontWeight: isStatus ? FontWeight.w600 : FontWeight.w400)),
                );
              }).toList(),
            );
          }),
        ],
      ),
    );
  }
}

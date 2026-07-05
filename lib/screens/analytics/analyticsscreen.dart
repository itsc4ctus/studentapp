import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:graphic/graphic.dart';
import 'package:studentapp/model/studentModel.dart';
import 'package:studentapp/services/bloc/student_bloc.dart';

// ─── Colour palette ──────────────────────────────────────────────────────────
const List<Color> _kPalette = [
  Color(0xFFFF6F00),
  Color(0xFF29B6F6),
  Color(0xFF66BB6A),
  Color(0xFFAB47BC),
  Color(0xFFEF5350),
  Color(0xFF26C6DA),
  Color(0xFFFFCA28),
  Color(0xFF8D6E63),
];

// ─── Helper: normalise department names ──────────────────────────────────────
String _normDept(String raw) => raw.trim().toUpperCase();

// ─── Helper: CGPA → grade label ──────────────────────────────────────────────
String _cgpaLabel(double cgpa) {
  if (cgpa >= 3.7) return 'A (>=3.7)';
  if (cgpa >= 3.0) return 'B (3-3.7)';
  if (cgpa >= 2.0) return 'C (2-3)';
  return 'D (<2)';
}

class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      body: BlocBuilder<StudentBloc, StudentState>(
        builder: (context, state) {
          return CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              // ── App bar ───────────────────────────────────────────────────
              SliverAppBar(
                expandedHeight: 120,
                collapsedHeight: 60,
                pinned: true,
                floating: false,
                backgroundColor: const Color(0xFFFF6F00),
                foregroundColor: Colors.white,
                elevation: 0,
                flexibleSpace: FlexibleSpaceBar(
                  collapseMode: CollapseMode.pin,
                  background: Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFFFF6F00), Color(0xFFFF8F00)],
                      ),
                    ),
                    child: SafeArea(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.analytics_rounded,
                                    color: Colors.white, size: 26),
                                const SizedBox(width: 10),
                                const Text(
                                  'Analytics',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 24,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            const Text(
                              'Student insights & statistics',
                              style: TextStyle(
                                  color: Colors.white70, fontSize: 13),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              // ── Content ───────────────────────────────────────────────────
              if (state is StudentLoading)
                const SliverFillRemaining(child: _LoadingView())
              else if (state is StudentError)
                SliverFillRemaining(
                    child: _ErrorView(message: state.errorMessage))
              else if (state is StudentLoaded)
                state.students.isEmpty
                    ? const SliverFillRemaining(child: _EmptyView())
                    : _AnalyticsBody(students: state.students)
              else
                const SliverFillRemaining(child: _EmptyView()),
            ],
          );
        },
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Loading / Error / Empty
// ─────────────────────────────────────────────────────────────────────────────

class _LoadingView extends StatelessWidget {
  const _LoadingView();
  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircularProgressIndicator(color: Color(0xFFFF6F00)),
          SizedBox(height: 18),
          Text('Loading analytics...',
              style: TextStyle(color: Colors.black54, fontSize: 15)),
        ],
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String message;
  const _ErrorView({required this.message});
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, color: Color(0xFFEF5350), size: 56),
            const SizedBox(height: 16),
            const Text('Failed to load data',
                style: TextStyle(
                    color: Colors.black87,
                    fontSize: 18,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(message,
                style: const TextStyle(color: Colors.black54, fontSize: 13),
                textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

class _EmptyView extends StatelessWidget {
  const _EmptyView();
  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.school_outlined, color: Colors.black26, size: 64),
          SizedBox(height: 16),
          Text('No students to analyse',
              style: TextStyle(color: Colors.black54, fontSize: 16)),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Main analytics body (SliverList)
// ─────────────────────────────────────────────────────────────────────────────

class _AnalyticsBody extends StatelessWidget {
  final List<StudentModel> students;
  const _AnalyticsBody({required this.students});

  @override
  Widget build(BuildContext context) {
    // ── Derived data ─────────────────────────────────────────────────────────
    final total = students.length;
    final avgCgpa =
        students.map((s) => s.cgpa).reduce((a, b) => a + b) / total;
    final highestCgpa =
        students.map((s) => s.cgpa).reduce((a, b) => a > b ? a : b);
    final lowestCgpa =
        students.map((s) => s.cgpa).reduce((a, b) => a < b ? a : b);

    // Department counts (normalised)
    final Map<String, int> deptCount = {};
    for (final s in students) {
      final key = _normDept(s.department);
      deptCount[key] = (deptCount[key] ?? 0) + 1;
    }

    // CGPA grade distribution
    final Map<String, int> gradeCount = {};
    for (final s in students) {
      final g = _cgpaLabel(s.cgpa);
      gradeCount[g] = (gradeCount[g] ?? 0) + 1;
    }

    // Top 3 by CGPA
    final sorted = [...students]
      ..sort((a, b) => b.cgpa.compareTo(a.cgpa));
    final top3 = sorted.take(3).toList();

    // Dept-wise avg CGPA for bar chart
    final Map<String, List<double>> deptCgpas = {};
    for (final s in students) {
      final key = _normDept(s.department);
      deptCgpas.putIfAbsent(key, () => []).add(s.cgpa);
    }
    final deptAvgData = deptCgpas.entries
        .map((e) => {
              'dept': e.key,
              'cgpa': e.value.reduce((a, b) => a + b) / e.value.length,
            })
        .toList();

    // Pie data for departments
    final deptPieData = deptCount.entries
        .map((e) => {'dept': e.key, 'count': e.value.toDouble()})
        .toList();

    // Pie data for grade distribution
    final gradePieData = gradeCount.entries
        .map((e) => {'grade': e.key, 'count': e.value.toDouble()})
        .toList();

    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      sliver: SliverList(
        delegate: SliverChildListDelegate([
          // ── Summary cards ───────────────────────────────────────────────
          const _SectionTitle(title: 'Overview'),
          
          _SummaryCards(
              total: total,
              avgCgpa: avgCgpa,
              highest: highestCgpa,
              lowest: lowestCgpa),
          const SizedBox(height: 28),

          // ── Top 3 students ──────────────────────────────────────────────
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const _SectionTitle(title: '🏆 Top 3 Students by CGPA'),
              IconButton(
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                icon: const Icon(
                  Icons.arrow_forward_ios_rounded,
                  color: Color(0xFFFF6F00),
                  size: 18,
                ),
                onPressed: () => _showAllRankings(context, sorted),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _Top3Podium(top3: top3),
          const SizedBox(height: 28),

          // // ── Department student-count pie chart ──────────────────────────
          // const _SectionTitle(title: '🎓 Students per Department'),
          // const SizedBox(height: 12),
          // _GlassCard(
          //   child: Column(
          //     children: [
          //       _DeptPieChart(data: deptPieData),
          //       const SizedBox(height: 12),
          //       _PieLegend(
          //         labels: deptPieData
          //             .map((e) => e['dept'] as String)
          //             .toList(),
          //       ),
          //     ],
          //   ),
          // ),
          // const SizedBox(height: 28),

          // ── CGPA grade distribution pie ─────────────────────────────────
          const _SectionTitle(title: '📊 CGPA Grade Distribution'),
          const SizedBox(height: 12),
          _GlassCard(
            child: Column(
              children: [
                _GradePieChart(data: gradePieData),
                const SizedBox(height: 12),
                _PieLegend(
                  labels: gradePieData
                      .map((e) => e['grade'] as String)
                      .toList(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),

          // ── Department avg CGPA bar chart ───────────────────────────────
          const _SectionTitle(title: '📈 Avg CGPA per Department'),
          const SizedBox(height: 12),
          _GlassCard(child: _DeptBarChart(data: deptAvgData)),
          const SizedBox(height: 28),

          // ── Department detail table ─────────────────────────────────────
          const _SectionTitle(title: '🏫 Department Details'),
          const SizedBox(height: 12),
          _DeptTable(deptCount: deptCount, deptCgpas: deptCgpas),
          const SizedBox(height: 16),
        ]),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Rankings Dialog
// ─────────────────────────────────────────────────────────────────────────────

void _showAllRankings(BuildContext context, List<StudentModel> sorted) {
  showDialog(
    context: context,
    builder: (context) {
      return AlertDialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        titlePadding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
        contentPadding: const EdgeInsets.symmetric(horizontal: 10),
        actionsPadding: const EdgeInsets.fromLTRB(10, 10, 20, 15),
        title: const Row(
          children: [
            Icon(Icons.emoji_events_rounded, color: Color(0xFFFF6F00), size: 24),
            SizedBox(width: 10),
            Text(
              'Leaderboard & Rankings',
              style: TextStyle(
                color: Colors.black87,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        content: SizedBox(
          width: double.maxFinite,
          height: min(450.0, sorted.length * 70.0 + 20),
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: sorted.length,
            itemBuilder: (context, index) {
              final student = sorted[index];
              final rank = index + 1;
              final isTop3 = rank <= 3;
              
              Color rankColor;
              String rankPrefix = '';
              if (rank == 1) {
                rankColor = const Color(0xFFFFCA28);
                rankPrefix = '🥇 ';
              } else if (rank == 2) {
                rankColor = const Color(0xFFB0BEC5);
                rankPrefix = '🥈 ';
              } else if (rank == 3) {
                rankColor = const Color(0xFFFF8A65);
                rankPrefix = '🥉 ';
              } else {
                rankColor = Colors.grey[600]!;
              }

              return Container(
                margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: isTop3 
                      ? rankColor.withValues(alpha: 0.12)
                      : Colors.grey[50],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isTop3 
                        ? rankColor.withValues(alpha: 0.3)
                        : Colors.grey[200]!,
                  ),
                ),
                child: Row(
                  children: [
                    SizedBox(
                      width: 45,
                      child: Text(
                        rankPrefix.isNotEmpty ? rankPrefix : '#$rank',
                        style: TextStyle(
                          color: isTop3 ? Colors.black87 : rankColor,
                          fontWeight: FontWeight.bold,
                          fontSize: rankPrefix.isNotEmpty ? 18 : 14,
                        ),
                      ),
                    ),
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: isTop3 ? rankColor.withValues(alpha: 0.2) : Colors.grey[200],
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isTop3 ? rankColor : Colors.grey[300]!,
                          width: 1.5,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          student.name.trim().isNotEmpty
                              ? student.name.trim().split(' ').map((p) => p[0].toUpperCase()).take(2).join()
                              : '?',
                          style: TextStyle(
                            color: isTop3 ? Colors.black87 : Colors.grey[700],
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            student.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.black87,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                          Text(
                            student.department.toUpperCase(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFF6F00).withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        student.cgpa.toStringAsFixed(2),
                        style: const TextStyle(
                          color: Color(0xFFFF6F00),
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text(
              'Close',
              style: TextStyle(
                color: Color(0xFFFF6F00),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      );
    },
  );
}

// ─────────────────────────────────────────────────────────────────────────────
// Section title
// ─────────────────────────────────────────────────────────────────────────────

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle({required this.title});
  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(
        color: Colors.black87,
        fontSize: 17,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.3,
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Glass card wrapper
// ─────────────────────────────────────────────────────────────────────────────

class _GlassCard extends StatelessWidget {
  final Widget child;
  const _GlassCard({required this.child});
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.withValues(alpha: 0.15)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Summary cards (4 mini stat cards)
// ─────────────────────────────────────────────────────────────────────────────

class _SummaryCards extends StatelessWidget {
  final int total;
  final double avgCgpa, highest, lowest;
  const _SummaryCards(
      {required this.total,
      required this.avgCgpa,
      required this.highest,
      required this.lowest});

  @override
  Widget build(BuildContext context) {
    final cards = [
      (
        'Total Students',
        '$total',
        Icons.people_rounded,
        const Color(0xFFFF6F00)
      ),
      (
        'Avg CGPA',
        avgCgpa.toStringAsFixed(2),
        Icons.grade_rounded,
        const Color(0xFF29B6F6)
      ),
      (
        'Highest CGPA',
        highest.toStringAsFixed(2),
        Icons.arrow_upward_rounded,
        const Color(0xFF66BB6A)
      ),
      (
        'Lowest CGPA',
        lowest.toStringAsFixed(2),
        Icons.arrow_downward_rounded,
        const Color(0xFFEF5350)
      ),
    ];
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      padding: EdgeInsets.zero,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.6,
      children: cards
          .map((c) =>
              _StatCard(label: c.$1, value: c.$2, icon: c.$3, color: c.$4))
          .toList(),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label, value;
  final IconData icon;
  final Color color;
  const _StatCard(
      {required this.label,
      required this.value,
      required this.icon,
      required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            color.withValues(alpha: 0.18),
            color.withValues(alpha: 0.06),
          ],
        ),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(value,
                  style: TextStyle(
                      color: color,
                      fontSize: 20,
                      fontWeight: FontWeight.w800)),
              Text(label,
                  style:
                      const TextStyle(color: Colors.black54, fontSize: 11)),
            ],
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Top 3 Podium
// ─────────────────────────────────────────────────────────────────────────────

class _Top3Podium extends StatelessWidget {
  final List<StudentModel> top3;
  const _Top3Podium({required this.top3});

  @override
  Widget build(BuildContext context) {
    // Arrange: 2nd | 1st | 3rd
    final ordered = <int>[];
    if (top3.length >= 2) ordered.add(1);
    ordered.add(0);
    if (top3.length >= 3) ordered.add(2);

    final medals = ['🥇', '🥈', '🥉'];
    final heights = [140.0, 110.0, 90.0];

    return _GlassCard(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: ordered.map((idx) {
          final s = top3[idx];
          final podiumH = heights[idx];
          final medal = medals[idx];
          final color = _kPalette[idx % _kPalette.length];
          return Expanded(
            child: Column(
              children: [
                // Avatar
                Container(
                  width: 52,
                  height: 52,
                  margin: const EdgeInsets.symmetric(horizontal: 8),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: color, width: 2.5),
                    color: color.withValues(alpha: 0.15),
                  ),
                  child: _InitialAvatar(name: s.name, color: color),
                ),
                const SizedBox(height: 6),
                Text(medal, style: const TextStyle(fontSize: 18)),
                const SizedBox(height: 2),
                Text(
                  s.name.split(' ').first,
                  style: const TextStyle(
                      color: Colors.black87,
                      fontSize: 12,
                      fontWeight: FontWeight.w600),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  s.cgpa.toStringAsFixed(2),
                  style: TextStyle(
                      color: color,
                      fontSize: 13,
                      fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 4),
                // Podium block
                Container(
                  height: podiumH,
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  decoration: BoxDecoration(
                    borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(10)),
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [color, color.withValues(alpha: 0.5)],
                    ),
                  ),
                  child: Center(
                    child: Text(
                      '#${idx + 1}',
                      style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                          fontSize: 16),
                    ),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _InitialAvatar extends StatelessWidget {
  final String name;
  final Color color;
  const _InitialAvatar({required this.name, required this.color});
  @override
  Widget build(BuildContext context) {
    final initials = name.trim().isNotEmpty
        ? name
            .trim()
            .split(' ')
            .map((p) => p[0].toUpperCase())
            .take(2)
            .join()
        : '?';
    return Center(
      child: Text(initials,
          style: TextStyle(
              color: color, fontWeight: FontWeight.w800, fontSize: 16)),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Department pie chart  (graphic package)
// ─────────────────────────────────────────────────────────────────────────────

class _DeptPieChart extends StatelessWidget {
  final List<Map<String, dynamic>> data;
  const _DeptPieChart({required this.data});

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) return const SizedBox.shrink();
    return SizedBox(
      height: 220,
      child: Chart<Map<String, dynamic>>(
        data: data,
        variables: {
          'dept': Variable(
            accessor: (d) => d['dept'] as String,
          ),
          'count': Variable(
            accessor: (d) => d['count'] as num,
          ),
        },
        marks: [
          IntervalMark(
            position: Varset('count') / Varset('dept'),
            color: ColorEncode(
              variable: 'dept',
              values: _kPalette,
            ),
            modifiers: [StackModifier()],
            label: LabelEncode(
              encoder: (tuple) => Label(
                (tuple['count'] as num).toStringAsFixed(0),
                LabelStyle(
                  textStyle: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                  align: Alignment.center,
                ),
              ),
            ),
          ),
        ],
        coord: PolarCoord(transposed: true, dimCount: 1),
        padding: (_) => const EdgeInsets.all(4),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// CGPA grade distribution pie chart
// ─────────────────────────────────────────────────────────────────────────────

class _GradePieChart extends StatelessWidget {
  final List<Map<String, dynamic>> data;
  const _GradePieChart({required this.data});

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) return const SizedBox.shrink();
    return SizedBox(
      height: 220,
      child: Chart<Map<String, dynamic>>(
        data: data,
        variables: {
          'grade': Variable(
            accessor: (d) => d['grade'] as String,
          ),
          'count': Variable(
            accessor: (d) => d['count'] as num,
          ),
        },
        marks: [
          IntervalMark(
            position: Varset('count') / Varset('grade'),
            color: ColorEncode(
              variable: 'grade',
              values: [
                const Color(0xFF66BB6A),
                const Color(0xFF29B6F6),
                const Color(0xFFFFCA28),
                const Color(0xFFEF5350),
              ],
            ),
            modifiers: [StackModifier()],
            label: LabelEncode(
              encoder: (tuple) => Label(
                (tuple['count'] as num).toStringAsFixed(0),
                LabelStyle(
                  textStyle: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                  align: Alignment.center,
                ),
              ),
            ),
          ),
        ],
        coord: PolarCoord(transposed: true, dimCount: 1),
        padding: (_) => const EdgeInsets.all(4),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Department avg CGPA horizontal bar chart
// ─────────────────────────────────────────────────────────────────────────────

class _DeptBarChart extends StatelessWidget {
  final List<Map<String, dynamic>> data;
  const _DeptBarChart({required this.data});

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) return const SizedBox.shrink();
    final chartHeight = max(180.0, data.length * 52.0);
    return SizedBox(
      height: chartHeight,
      child: Chart<Map<String, dynamic>>(
        data: data,
        variables: {
          'dept': Variable(
            accessor: (d) => d['dept'] as String,
          ),
          'cgpa': Variable(
            accessor: (d) => d['cgpa'] as num,
            scale: LinearScale(min: 0, max: 4.0),
          ),
        },
        marks: [
          IntervalMark(
            position: Varset('dept') * Varset('cgpa'),
            color: ColorEncode(
              variable: 'dept',
              values: _kPalette,
            ),
            label: LabelEncode(
              encoder: (tuple) => Label(
                (tuple['cgpa'] as num).toStringAsFixed(2),
                LabelStyle(
                  textStyle: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                  align: Alignment.centerRight,
                ),
              ),
            ),
          ),
        ],
        coord: RectCoord(transposed: true),
        axes: [
          AxisGuide(
            label: LabelStyle(
              textStyle: const TextStyle(color: Colors.black54, fontSize: 10),
            ),
          ),
          AxisGuide(
            label: LabelStyle(
              textStyle: const TextStyle(color: Colors.black54, fontSize: 10),
            ),
          ),
        ],
        padding: (_) => const EdgeInsets.fromLTRB(60, 8, 24, 28),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Pie legend
// ─────────────────────────────────────────────────────────────────────────────

class _PieLegend extends StatelessWidget {
  final List<String> labels;
  const _PieLegend({required this.labels});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 12,
      runSpacing: 8,
      alignment: WrapAlignment.center,
      children: labels.asMap().entries.map((e) {
        final color = _kPalette[e.key % _kPalette.length];
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
                width: 10,
                height: 10,
                decoration:
                    BoxDecoration(color: color, shape: BoxShape.circle)),
            const SizedBox(width: 5),
            Text(e.value,
                style:
                    const TextStyle(color: Colors.black87, fontSize: 11)),
          ],
        );
      }).toList(),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Department detail table
// ─────────────────────────────────────────────────────────────────────────────

class _DeptTable extends StatelessWidget {
  final Map<String, int> deptCount;
  final Map<String, List<double>> deptCgpas;
  const _DeptTable({required this.deptCount, required this.deptCgpas});

  @override
  Widget build(BuildContext context) {
    final entries = deptCount.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return _GlassCard(
      child: Column(
        children: [
          // Header
          const Padding(
            padding: EdgeInsets.only(bottom: 10),
            child: Row(
              children: [
                Expanded(
                  flex: 3,
                  child: Text('Department',
                      style: TextStyle(
                          color: Color(0xFFFF6F00),
                          fontWeight: FontWeight.w700,
                          fontSize: 12)),
                ),
                Expanded(
                  child: Text('Students',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          color: Color(0xFFFF6F00),
                          fontWeight: FontWeight.w700,
                          fontSize: 12)),
                ),
                Expanded(
                  child: Text('Avg CGPA',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          color: Color(0xFFFF6F00),
                          fontWeight: FontWeight.w700,
                          fontSize: 12)),
                ),
              ],
            ),
          ),
          Divider(color: Colors.grey[200], height: 1),
          const SizedBox(height: 6),
          ...entries.asMap().entries.map((entry) {
            final idx = entry.key;
            final dept = entry.value.key;
            final count = entry.value.value;
            final cgpas = deptCgpas[dept] ?? [];
            final avg = cgpas.isEmpty
                ? 0.0
                : cgpas.reduce((a, b) => a + b) / cgpas.length;
            final color = _kPalette[idx % _kPalette.length];

            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  Container(
                    width: 6,
                    height: 6,
                    margin: const EdgeInsets.only(right: 8),
                    decoration:
                        BoxDecoration(color: color, shape: BoxShape.circle),
                  ),
                  Expanded(
                    flex: 3,
                    child: Text(dept,
                        style: const TextStyle(
                            color: Colors.black87,
                            fontSize: 13,
                            fontWeight: FontWeight.w600)),
                  ),
                  Expanded(
                    child: Text('$count',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            color: Colors.black54, fontSize: 13)),
                  ),
                  Expanded(
                    child: Text(avg.toStringAsFixed(2),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            color: color,
                            fontSize: 13,
                            fontWeight: FontWeight.w700)),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}

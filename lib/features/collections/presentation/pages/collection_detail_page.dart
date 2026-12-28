import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:share_plus/share_plus.dart';
import 'package:snapbug/core/constants/app_colors.dart';
import 'package:snapbug/core/constants/app_strings.dart';
import 'package:snapbug/core/di/service_locator.dart';
import 'package:snapbug/core/widgets/empty_state_view.dart';
import 'package:snapbug/features/collections/domain/models/bug_collection.dart';
import 'package:snapbug/features/collections/domain/models/issue_severity.dart';
import 'package:snapbug/features/collections/domain/repositories/collections_repository.dart';
import 'package:snapbug/features/collections/presentation/bloc/collection_detail_cubit.dart';
import 'package:snapbug/features/collections/presentation/pages/issue_detail_page.dart';
import 'package:snapbug/features/collections/presentation/widgets/issue_card.dart';

class CollectionDetailPage extends StatelessWidget {
  const CollectionDetailPage({super.key, required this.collection});

  final BugCollection collection;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => CollectionDetailCubit(
        sl<CollectionsRepository>(),
        collection,
      )..loadIssues(),
      child: const _CollectionDetailView(),
    );
  }
}

class _CollectionDetailView extends StatelessWidget {
  const _CollectionDetailView();

  Future<void> _exportZip(BuildContext context) async {
    final cubit = context.read<CollectionDetailCubit>();
    if (cubit.state.issues.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(AppStrings.exportEmpty)),
      );
      return;
    }

    final path = await cubit.exportZip();
    if (!context.mounted) return;
    if (path == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(cubit.state.errorMessage ?? 'Export failed'),
          backgroundColor: AppColors.accentCoral,
        ),
      );
      return;
    }

    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(path)],
        subject: 'SnapBug Report: ${cubit.state.collection.name}',
        text:
            'QA issue bundle for ${cubit.state.collection.name} (${cubit.state.issues.length} issues) — includes README_FOR_AI.md, issues.json, screenshots, and voice notes.',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return BlocBuilder<CollectionDetailCubit, CollectionDetailState>(
      builder: (context, state) {
        final cubit = context.read<CollectionDetailCubit>();
        final col = state.collection;
        final accent = Color(col.colorValue);
        final filtered = state.filteredIssues;

        return Scaffold(
          appBar: AppBar(
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 10.r,
                      height: 10.r,
                      decoration: BoxDecoration(
                        color: accent,
                        shape: BoxShape.circle,
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Flexible(
                      child: Text(
                        col.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                  ],
                ),
                if (col.packageName.isNotEmpty)
                  Text(
                    col.packageName,
                    style: TextStyle(
                      fontSize: 11.sp,
                      color: theme.colorScheme.onSurfaceVariant,
                      fontFamily: 'monospace',
                    ),
                  ),
              ],
            ),
            actions: [
              Padding(
                padding: EdgeInsets.only(right: 10.w),
                child: FilledButton.tonalIcon(
                  onPressed: state.exporting ? null : () => _exportZip(context),
                  icon: state.exporting
                      ? SizedBox(
                          width: 14.r,
                          height: 14.r,
                          child: const CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Icon(Icons.archive_outlined, size: 18.r),
                  label: Text(
                    state.exporting
                        ? 'Exporting...'
                        : AppStrings.exportCollection,
                    style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ),
          body: Column(
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 8.h),
                child: TextField(
                  onChanged: cubit.setSearchQuery,
                  decoration: InputDecoration(
                    hintText: AppStrings.searchIssuesHint,
                    prefixIcon: Icon(Icons.search_rounded, size: 20.r),
                    isDense: true,
                  ),
                ),
              ),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
                child: Row(
                  children: [
                    ChoiceChip(
                      label: Text('${AppStrings.all} (${state.issues.length})'),
                      selected: state.severityFilter == null,
                      onSelected: (_) => cubit.setSeverityFilter(null),
                    ),
                    SizedBox(width: 8.w),
                    ...IssueSeverity.values.map((sev) {
                      final active = state.severityFilter == sev;
                      return Padding(
                        padding: EdgeInsets.only(right: 8.w),
                        child: ChoiceChip(
                          label: Text(sev.label),
                          selected: active,
                          selectedColor: sev.color.withValues(alpha: 0.22),
                          labelStyle: TextStyle(
                            color: active
                                ? sev.color
                                : theme.colorScheme.onSurface,
                            fontWeight: FontWeight.w600,
                          ),
                          onSelected: (_) => cubit.setSeverityFilter(sev),
                        ),
                      );
                    }),
                  ],
                ),
              ),
              SizedBox(height: 6.h),
              Expanded(
                child: state.loading
                    ? const Center(child: CircularProgressIndicator())
                    : filtered.isEmpty
                        ? EmptyStateView(
                            icon: Icons.photo_camera_outlined,
                            title: state.issues.isEmpty
                                ? AppStrings.noIssuesTitle
                                : 'No matching issues',
                            subtitle: state.issues.isEmpty
                                ? AppStrings.noIssuesSubtitle
                                : 'Try clearing your search or severity filter.',
                          )
                        : RefreshIndicator(
                            onRefresh: cubit.loadIssues,
                            child: ListView.builder(
                              padding: EdgeInsets.fromLTRB(16.w, 6.h, 16.w, 28.h),
                              itemCount: filtered.length,
                              itemBuilder: (_, index) {
                                final issue = filtered[index];
                                return IssueCard(
                                  issue: issue,
                                  onTap: () async {
                                    await Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            IssueDetailPage(issue: issue),
                                      ),
                                    );
                                    if (context.mounted) {
                                      cubit.loadIssues();
                                    }
                                  },
                                );
                              },
                            ),
                          ),
              ),
            ],
          ),
        );
      },
    );
  }
}

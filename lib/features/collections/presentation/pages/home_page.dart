import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import 'package:snapbug/core/constants/app_colors.dart';
import 'package:snapbug/core/constants/app_strings.dart';
import 'package:snapbug/core/di/service_locator.dart';
import 'package:snapbug/core/widgets/empty_state_view.dart';
import 'package:snapbug/features/assistive/domain/models/assistive_status.dart';
import 'package:snapbug/features/assistive/domain/repositories/assistive_repository.dart';
import 'package:snapbug/features/assistive/presentation/bloc/assistive_cubit.dart';
import 'package:snapbug/features/assistive/presentation/widgets/assistive_control_card.dart';
import 'package:snapbug/features/capture/presentation/pages/capture_editor_page.dart';
import 'package:snapbug/features/collections/domain/models/bug_collection.dart';
import 'package:snapbug/features/collections/presentation/bloc/collections_cubit.dart';
import 'package:snapbug/features/collections/presentation/bloc/collections_state.dart';
import 'package:snapbug/features/collections/presentation/pages/collection_detail_page.dart';
import 'package:snapbug/features/collections/presentation/widgets/collection_card.dart';
import 'package:snapbug/features/collections/presentation/widgets/collection_form_dialog.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with WidgetsBindingObserver {
  StreamSubscription<Map<String, dynamic>>? _eventSub;
  String? _lastOpenedCapturePath;
  bool _editorOpen = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initData();
    _listenForCaptures();
  }

  Future<void> _initData() async {
    await Future.wait([
      context.read<AssistiveCubit>().refreshStatus(),
      context.read<CollectionsCubit>().loadCollections(),
    ]);
    await _checkPendingCapture();
  }

  void _listenForCaptures() {
    _eventSub = sl<AssistiveRepository>().nativeEvents.listen((event) {
      if (event['type'] == 'capture') {
        final capture = CapturedScreenEvent.fromMap(event);
        _openCaptureEditor(
          capture.imagePath,
          packageName: capture.packageName,
          capturedAtMillis: capture.capturedAtMillis,
        );
      }
    });
  }

  Future<void> _checkPendingCapture() async {
    final pending = await sl<AssistiveRepository>().consumePendingCapture();
    if (pending != null) {
      await _openCaptureEditor(
        pending.imagePath,
        packageName: pending.packageName,
        capturedAtMillis: pending.capturedAtMillis,
      );
    }
  }

  Future<void> _openCaptureEditor(
    String imagePath, {
    String packageName = '',
    int? capturedAtMillis,
  }) async {
    if (!mounted || imagePath.isEmpty) return;
    if (_editorOpen && _lastOpenedCapturePath == imagePath) return;
    if (_lastOpenedCapturePath == imagePath) return;
    _lastOpenedCapturePath = imagePath;
    _editorOpen = true;
    await Navigator.of(context).push(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => CaptureEditorPage(
          rawImagePath: imagePath,
          detectedPackage: packageName,
          capturedAtMillis: capturedAtMillis,
        ),
      ),
    );
    _editorOpen = false;
    if (mounted) {
      final collectionsCubit = context.read<CollectionsCubit>();
      final assistiveCubit = context.read<AssistiveCubit>();
      await collectionsCubit.loadCollections();
      await assistiveCubit.refreshStatus();
    }
  }

  Future<void> _importFromGallery() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked == null || !mounted) return;
    await _openCaptureEditor(
      picked.path,
      capturedAtMillis: DateTime.now().millisecondsSinceEpoch,
    );
  }

  Future<void> _createCollection() async {
    final form = await CollectionFormDialog.show(context);
    if (form == null || !mounted) return;
    await context.read<CollectionsCubit>().createCollection(
          name: form.name,
          packageName: form.packageName,
          description: form.description,
          colorValue: form.colorValue,
        );
  }

  Future<void> _editCollection(BugCollection col) async {
    final form = await CollectionFormDialog.show(context, existing: col);
    if (form == null || !mounted) return;
    await context.read<CollectionsCubit>().updateCollection(
          col.copyWith(
            name: form.name,
            packageName: form.packageName,
            description: form.description,
            colorValue: form.colorValue,
          ),
        );
  }

  Future<void> _deleteCollection(BugCollection col) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text(AppStrings.deleteCollection),
        content: Text(
          '${AppStrings.deleteCollectionConfirm}\n\n"${col.name}" (${col.issueCount} issues)',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text(AppStrings.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.accentCoral,
              foregroundColor: Colors.white,
            ),
            child: const Text(AppStrings.delete),
          ),
        ],
      ),
    );
    if (ok == true && mounted) {
      await context.read<CollectionsCubit>().deleteCollection(col.id);
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      context.read<AssistiveCubit>().refreshStatus();
      _checkPendingCapture();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _eventSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  AppStrings.appName,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.4,
                  ),
                ),
                SizedBox(width: 8.w),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 7.w, vertical: 2.h),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Text(
                    'v${AppStrings.appVersion}',
                    style: TextStyle(
                      fontSize: 10.sp,
                      fontWeight: FontWeight.w700,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ),
              ],
            ),
            Text(
              AppStrings.appSubtitle,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        toolbarHeight: 70.h,
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await Future.wait([
            context.read<AssistiveCubit>().refreshStatus(),
            context.read<CollectionsCubit>().loadCollections(),
          ]);
        },
        child: ListView(
          padding: EdgeInsets.fromLTRB(16.w, 6.h, 16.w, 96.h),
          children: [
            AssistiveControlCard(onImportScreenshot: _importFromGallery),
            SizedBox(height: 22.h),
            Row(
              children: [
                Text(
                  AppStrings.collections,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const Spacer(),
                TextButton.icon(
                  onPressed: _createCollection,
                  icon: Icon(Icons.add_rounded, size: 18.r),
                  label: const Text(AppStrings.newCollection),
                ),
              ],
            ),
            SizedBox(height: 6.h),
            BlocBuilder<CollectionsCubit, CollectionsState>(
              builder: (context, state) {
                if (state.loading) {
                  return Padding(
                    padding: EdgeInsets.symmetric(vertical: 48.h),
                    child: const Center(child: CircularProgressIndicator()),
                  );
                }
                if (state.collections.isEmpty) {
                  return EmptyStateView(
                    icon: Icons.folder_copy_outlined,
                    title: AppStrings.noCollectionsTitle,
                    subtitle: AppStrings.noCollectionsSubtitle,
                    action: FilledButton.icon(
                      onPressed: _createCollection,
                      icon: const Icon(Icons.add_rounded),
                      label: const Text(AppStrings.newCollection),
                    ),
                  );
                }
                return Column(
                  children: state.collections.map((col) {
                    return CollectionCard(
                      collection: col,
                      onTap: () async {
                        await Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) =>
                                CollectionDetailPage(collection: col),
                          ),
                        );
                        if (context.mounted) {
                          context.read<CollectionsCubit>().loadCollections();
                        }
                      },
                      onEdit: () => _editCollection(col),
                      onDelete: () => _deleteCollection(col),
                    );
                  }).toList(),
                );
              },
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _createCollection,
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: theme.colorScheme.onPrimary,
        icon: const Icon(Icons.create_new_folder_outlined),
        label: const Text(
          AppStrings.newCollection,
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}

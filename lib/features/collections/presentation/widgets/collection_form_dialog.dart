import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:snapbug/core/constants/app_colors.dart';
import 'package:snapbug/core/constants/app_strings.dart';
import 'package:snapbug/features/collections/domain/models/bug_collection.dart';

class CollectionFormResult {
  const CollectionFormResult({
    required this.name,
    required this.packageName,
    required this.description,
    required this.colorValue,
  });

  final String name;
  final String packageName;
  final String description;
  final int colorValue;
}

class CollectionFormDialog extends StatefulWidget {
  const CollectionFormDialog({
    super.key,
    this.existing,
    this.suggestedPackageName = '',
  });

  final BugCollection? existing;
  final String suggestedPackageName;

  static Future<CollectionFormResult?> show(
    BuildContext context, {
    BugCollection? existing,
    String suggestedPackageName = '',
  }) {
    return showDialog<CollectionFormResult>(
      context: context,
      builder: (_) => CollectionFormDialog(
        existing: existing,
        suggestedPackageName: suggestedPackageName,
      ),
    );
  }

  @override
  State<CollectionFormDialog> createState() => _CollectionFormDialogState();
}

class _CollectionFormDialogState extends State<CollectionFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _pkgCtrl;
  late final TextEditingController _descCtrl;
  late int _colorValue;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.existing?.name ?? '');
    _pkgCtrl = TextEditingController(
      text: widget.existing?.packageName ?? widget.suggestedPackageName,
    );
    _descCtrl = TextEditingController(text: widget.existing?.description ?? '');
    _colorValue = widget.existing?.colorValue ??
        AppColors.collectionPalette.first.toARGB32();
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _pkgCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.existing != null;
    final theme = Theme.of(context);
    return AlertDialog(
      title: Text(
        isEdit ? AppStrings.editCollection : AppStrings.newCollection,
        style: const TextStyle(fontWeight: FontWeight.w800),
      ),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _nameCtrl,
                autofocus: true,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: AppStrings.collectionNameLabel,
                  hintText: AppStrings.collectionNameHint,
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) {
                    return 'Enter a collection name';
                  }
                  return null;
                },
              ),
              SizedBox(height: 12.h),
              TextFormField(
                controller: _pkgCtrl,
                decoration: const InputDecoration(
                  labelText: AppStrings.packageNameLabel,
                  hintText: AppStrings.packageNameHint,
                ),
              ),
              SizedBox(height: 12.h),
              TextFormField(
                controller: _descCtrl,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: AppStrings.descriptionLabel,
                  hintText: AppStrings.descriptionHint,
                ),
              ),
              SizedBox(height: 14.h),
              Text(
                'Color',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 8.h),
              Wrap(
                spacing: 10.w,
                children: AppColors.collectionPalette.map((color) {
                  final selected = _colorValue == color.toARGB32();
                  return GestureDetector(
                    onTap: () => setState(() => _colorValue = color.toARGB32()),
                    child: Container(
                      width: 30.r,
                      height: 30.r,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                        border: selected
                            ? Border.all(
                                color: theme.colorScheme.onSurface,
                                width: 2.5,
                              )
                            : null,
                      ),
                      child: selected
                          ? Icon(
                              Icons.check_rounded,
                              size: 16.r,
                              color: Colors.black87,
                            )
                          : null,
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text(AppStrings.cancel),
        ),
        FilledButton(
          onPressed: () {
            if (!_formKey.currentState!.validate()) return;
            Navigator.of(context).pop(
              CollectionFormResult(
                name: _nameCtrl.text.trim(),
                packageName: _pkgCtrl.text.trim(),
                description: _descCtrl.text.trim(),
                colorValue: _colorValue,
              ),
            );
          },
          child: Text(isEdit ? AppStrings.save : AppStrings.create),
        ),
      ],
    );
  }
}

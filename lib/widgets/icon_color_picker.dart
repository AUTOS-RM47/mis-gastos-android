import 'package:material_ui/material_ui.dart';

import '../data/icon_catalog.dart';

class IconColorDialogResult {
  const IconColorDialogResult({
    required this.name,
    required this.iconKey,
    required this.colorValue,
  });

  final String name;
  final String iconKey;
  final int colorValue;
}

Future<IconColorDialogResult?> showIconEntityEditorDialog({
  required BuildContext context,
  required String title,
  required String nameLabel,
  String initialName = '',
  String initialIconKey = 'category',
  int initialColorValue = 0xFF1565C0,
  bool showColorPicker = true,
}) {
  return showDialog<IconColorDialogResult>(
    context: context,
    builder: (ctx) => _IconEntityEditorDialog(
      title: title,
      nameLabel: nameLabel,
      initialName: initialName,
      initialIconKey: initialIconKey,
      initialColorValue: initialColorValue,
      showColorPicker: showColorPicker,
    ),
  );
}

class _IconEntityEditorDialog extends StatefulWidget {
  const _IconEntityEditorDialog({
    required this.title,
    required this.nameLabel,
    required this.initialName,
    required this.initialIconKey,
    required this.initialColorValue,
    required this.showColorPicker,
  });

  final String title;
  final String nameLabel;
  final String initialName;
  final String initialIconKey;
  final int initialColorValue;
  final bool showColorPicker;

  @override
  State<_IconEntityEditorDialog> createState() =>
      _IconEntityEditorDialogState();
}

class _IconEntityEditorDialogState extends State<_IconEntityEditorDialog> {
  late final TextEditingController _nameController;
  late String _selectedIcon;
  late int _selectedColor;
  String _iconFilter = '';

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialName);
    _selectedIcon = widget.initialIconKey;
    _selectedColor = widget.initialColorValue;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final filteredIcons = IconCatalog.entries.where((e) {
      if (_iconFilter.isEmpty) return true;
      final q = _iconFilter.toLowerCase();
      return e.label.toLowerCase().contains(q) ||
          e.group.toLowerCase().contains(q);
    }).toList();

    return AlertDialog(
      title: Text(widget.title),
      content: SizedBox(
        width: 360,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: Color(
                      _selectedColor,
                    ).withValues(alpha: 0.16),
                    child: Icon(
                      IconCatalog.iconFor(_selectedIcon),
                      color: Color(_selectedColor),
                      size: 26,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: _nameController,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: InputDecoration(
                        labelText: widget.nameLabel,
                        border: const OutlineInputBorder(),
                        isDense: true,
                      ),
                    ),
                  ),
                ],
              ),
              if (widget.showColorPicker) ...[
                const SizedBox(height: 16),
                Text('Color', style: theme.textTheme.labelLarge),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: IconCatalog.palette.map((c) {
                    final selected = c == _selectedColor;
                    return GestureDetector(
                      onTap: () => setState(() => _selectedColor = c),
                      child: Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          color: Color(c),
                          shape: BoxShape.circle,
                          border: selected
                              ? Border.all(
                                  color: theme.colorScheme.onSurface,
                                  width: 2.5,
                                )
                              : null,
                        ),
                        child: selected
                            ? const Icon(
                                Icons.check,
                                size: 16,
                                color: Colors.white,
                              )
                            : null,
                      ),
                    );
                  }).toList(),
                ),
              ],
              const SizedBox(height: 16),
              Text('Icono', style: theme.textTheme.labelLarge),
              const SizedBox(height: 8),
              TextField(
                decoration: const InputDecoration(
                  hintText: 'Buscar icono (ej. café, auto, tarjeta)...',
                  prefixIcon: Icon(Icons.search, size: 18),
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
                onChanged: (v) => setState(() => _iconFilter = v),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 200,
                child: GridView.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 5,
                    mainAxisSpacing: 6,
                    crossAxisSpacing: 6,
                  ),
                  itemCount: filteredIcons.length,
                  itemBuilder: (context, index) {
                    final entry = filteredIcons[index];
                    final isSelected = entry.key == _selectedIcon;
                    return Tooltip(
                      message: entry.label,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(10),
                        onTap: () => setState(() => _selectedIcon = entry.key),
                        child: Container(
                          decoration: BoxDecoration(
                            color: isSelected
                                ? Color(_selectedColor).withValues(alpha: 0.18)
                                : theme.colorScheme.surfaceContainerHighest
                                      .withValues(alpha: 0.45),
                            borderRadius: BorderRadius.circular(10),
                            border: isSelected
                                ? Border.all(
                                    color: Color(_selectedColor),
                                    width: 2,
                                  )
                                : null,
                          ),
                          child: Icon(
                            entry.icon,
                            color: isSelected
                                ? Color(_selectedColor)
                                : theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: () {
            final name = _nameController.text.trim();
            if (name.isEmpty) return;
            Navigator.pop(
              context,
              IconColorDialogResult(
                name: name,
                iconKey: _selectedIcon,
                colorValue: _selectedColor,
              ),
            );
          },
          child: const Text('Guardar'),
        ),
      ],
    );
  }
}

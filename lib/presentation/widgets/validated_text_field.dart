import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../domain/validation/input_validation.dart';

class ValidatedTextField extends StatefulWidget {
  const ValidatedTextField({
    super.key,
    required this.controller,
    required this.label,
    required this.validator,
    required this.errorText,
    this.focusNode,
    this.nextFocusNode,
    this.keyboardType,
    this.textCapitalization = TextCapitalization.none,
    this.textInputAction = TextInputAction.next,
    this.inputFormatters = const [],
    this.autofocus = false,
    this.counterLimit,
    this.counterTextBuilder,
    this.warningText,
    this.helperText,
    this.semanticLabel,
    this.minLines,
    this.maxLines = 1,
    this.onChanged,
  });

  final TextEditingController controller;
  final String label;
  final ValidationResult Function(String value) validator;
  final String Function(ValidationResult result) errorText;
  final FocusNode? focusNode;
  final FocusNode? nextFocusNode;
  final TextInputType? keyboardType;
  final TextCapitalization textCapitalization;
  final TextInputAction textInputAction;
  final List<TextInputFormatter> inputFormatters;
  final bool autofocus;
  final int? counterLimit;
  final String Function(int count, int limit)? counterTextBuilder;
  final String? warningText;
  final String? helperText;
  final String? semanticLabel;
  final int? minLines;
  final int? maxLines;
  final ValueChanged<String>? onChanged;

  @override
  State<ValidatedTextField> createState() => ValidatedTextFieldState();
}

class ValidatedTextFieldState extends State<ValidatedTextField> {
  late FocusNode _focusNode;
  bool _ownsFocusNode = false;
  bool _touched = false;
  ValidationResult? _result;

  @override
  void initState() {
    super.initState();
    _ownsFocusNode = widget.focusNode == null;
    _focusNode = widget.focusNode ?? FocusNode();
    _focusNode.addListener(_handleFocusChange);
  }

  @override
  void didUpdateWidget(covariant ValidatedTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusNode == widget.focusNode) return;
    _focusNode.removeListener(_handleFocusChange);
    if (_ownsFocusNode) _focusNode.dispose();
    _ownsFocusNode = widget.focusNode == null;
    _focusNode = widget.focusNode ?? FocusNode();
    _focusNode.addListener(_handleFocusChange);
  }

  void _handleFocusChange() {
    if (_focusNode.hasFocus) {
      unawaited(
        Future<void>.delayed(const Duration(milliseconds: 180), () async {
          if (mounted && _focusNode.hasFocus) {
            await Scrollable.ensureVisible(
              context,
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOut,
              alignment: 0.18,
            );
          }
        }),
      );
      return;
    }
    _touched = true;
    _updateValidation();
  }

  void _updateValidation() {
    if (!mounted) return;
    setState(() {
      _result = widget.validator(widget.controller.text);
    });
  }

  bool validateAndFocus() {
    _touched = true;
    _result = widget.validator(widget.controller.text);
    setState(() {});
    if (_result!.hasError) {
      _focusNode.requestFocus();
      return false;
    }
    return true;
  }

  void focus() => _focusNode.requestFocus();

  @override
  void dispose() {
    _focusNode.removeListener(_handleFocusChange);
    if (_ownsFocusNode) _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final result = _touched ? _result : null;
    final error = result?.hasError == true ? widget.errorText(result!) : null;
    final warning = widget.warningText;
    final counter = widget.counterLimit == null
        ? null
        : widget.counterTextBuilder?.call(
                widget.controller.text.characters.length,
                widget.counterLimit!,
              ) ??
              '${widget.controller.text.characters.length}/${widget.counterLimit}';
    final field = TextField(
      controller: widget.controller,
      focusNode: _focusNode,
      autofocus: widget.autofocus,
      keyboardType: widget.keyboardType,
      textCapitalization: widget.textCapitalization,
      textInputAction: widget.textInputAction,
      inputFormatters: widget.inputFormatters,
      minLines: widget.minLines,
      maxLines: widget.maxLines,
      scrollPhysics: const ClampingScrollPhysics(),
      onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
      onChanged: (value) {
        if (_touched || widget.counterLimit != null) {
          _touched = true;
          _updateValidation();
        }
        widget.onChanged?.call(value);
        if (widget.counterLimit != null) setState(() {});
      },
      onSubmitted: (_) {
        final next = widget.nextFocusNode;
        if (next != null) {
          next.requestFocus();
        } else {
          _focusNode.unfocus();
        }
      },
      decoration: InputDecoration(
        labelText: widget.label,
        helperText: widget.helperText,
        counterText: counter,
        error: error == null
            ? null
            : Semantics(
                liveRegion: true,
                container: true,
                label: error,
                child: Row(
                  children: [
                    const Icon(Icons.error_outline, size: 16),
                    const SizedBox(width: 6),
                    Expanded(child: Text(error)),
                  ],
                ),
              ),
        helper: warning == null
            ? null
            : Semantics(
                liveRegion: true,
                child: Text(
                  warning,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.tertiary,
                  ),
                ),
              ),
      ),
    );
    return widget.semanticLabel == null
        ? field
        : Semantics(label: widget.semanticLabel, textField: true, child: field);
  }
}

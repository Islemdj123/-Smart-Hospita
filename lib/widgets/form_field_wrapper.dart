import 'package:flutter/material.dart';

class FormFieldWrapper extends StatefulWidget {
  final String label;
  final String? hint;
  final TextEditingController? controller;
  final TextInputType keyboardType;
  final String? Function(String?)? validator;
  final String? suffix;
  final IconData? prefixIcon;
  final IconData? icon;
  final int? maxLines;
  final int? minLines;
  final ValueChanged<String>? onChanged;
  final bool isPassword;

  const FormFieldWrapper({
    Key? key,
    required this.label,
    this.hint,
    this.controller,
    this.keyboardType = TextInputType.text,
    this.validator,
    this.suffix,
    this.prefixIcon,
    this.icon,
    this.maxLines = 1,
    this.minLines,
    this.onChanged,
    this.isPassword = false,
  }) : super(key: key);

  @override
  State<FormFieldWrapper> createState() => _FormFieldWrapperState();
}

class _FormFieldWrapperState extends State<FormFieldWrapper> {
  late bool _obscureText;

  @override
  void initState() {
    super.initState();
    _obscureText = widget.isPassword;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text(
            widget.label,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        TextFormField(
          controller: widget.controller,
          decoration: InputDecoration(
            hintText: widget.hint,
            prefixIcon: (widget.prefixIcon ?? widget.icon) != null
                ? Icon(widget.prefixIcon ?? widget.icon)
                : null,
            suffixText: widget.suffix,
            suffixStyle: Theme.of(context).textTheme.bodySmall,
            suffixIcon: widget.isPassword
                ? IconButton(
                    icon: Icon(
                      _obscureText ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                    ),
                    onPressed: () {
                      setState(() {
                        _obscureText = !_obscureText;
                      });
                    },
                  )
                : null,
          ),
          keyboardType: widget.keyboardType,
          validator: widget.validator,
          maxLines: widget.isPassword ? 1 : widget.maxLines,
          minLines: widget.minLines,
          onChanged: widget.onChanged,
          obscureText: _obscureText,
        ),
      ],
    );
  }
}

class FormSection extends StatelessWidget {
  final String title;
  final List<Widget> children;
  final EdgeInsets padding;

  const FormSection({
    Key? key,
    required this.title,
    required this.children,
    this.padding = const EdgeInsets.all(16),
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: padding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 20),
            ...children.expand((child) => [
              child,
              const SizedBox(height: 14),
            ]).toList()
              ..removeLast(),
          ],
        ),
      ),
    );
  }
}

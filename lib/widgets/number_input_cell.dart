import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class NumberInputCell extends StatefulWidget {
  final double value;
  final double max;
  final ValueChanged<double> onChanged;
  final bool isInteger;

  const NumberInputCell({
    super.key,
    required this.value,
    required this.max,
    required this.onChanged,
    this.isInteger = false,
  });

  @override
  State<NumberInputCell> createState() => _NumberInputCellState();
}

class _NumberInputCellState extends State<NumberInputCell> {
  late TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: _formatValue(widget.value));
  }

  @override
  void didUpdateWidget(covariant NumberInputCell oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) {
      if (double.tryParse(_controller.text) != widget.value) {
        _controller.text = _formatValue(widget.value);
      }
    }
  }

  String _formatValue(double val) {
    if (widget.isInteger) {
      return val.toInt().toString();
    }
    return val.toString().replaceAll(RegExp(r"([.]*0+)(?!.*\d)"), "");
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      textAlign: TextAlign.center,
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
      ],
      decoration: const InputDecoration(
        isDense: true,
        contentPadding: EdgeInsets.symmetric(horizontal: 4, vertical: 12),
        border: OutlineInputBorder(),
      ),
      onChanged: (val) {
        if (val.isEmpty) {
          widget.onChanged(0);
          return;
        }

        double? parsed = double.tryParse(val);
        if (parsed == null) return;

        if (parsed > widget.max) {
          parsed = widget.max;
          String newText = _formatValue(parsed);
          _controller.value = TextEditingValue(
            text: newText,
            selection: TextSelection.collapsed(offset: newText.length),
          );
        }

        widget.onChanged(parsed);
      },
    );
  }
}

import 'package:financial_calculator/core/widgets/glass_container.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

enum _CalculatorOperation {
  add,
  subtract,
  multiply,
  divide,
}

enum _CalculatorButtonType {
  number,
  utility,
  operator,
  equal,
}

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  String _currentOperand = '0';
  String _previousOperand = '';
  _CalculatorOperation? _operation;
  bool _resetScreen = false;

  void _appendNumber(String number) {
    if (_currentOperand == 'Error' || _currentOperand == '0' || _resetScreen) {
      setState(() {
        _currentOperand = number;
        _resetScreen = false;
      });
      return;
    }

    if (_currentOperand.length >= 16) {
      return;
    }

    setState(() {
      _currentOperand += number;
    });
  }

  void _appendDecimal() {
    setState(() {
      if (_currentOperand == 'Error' || _resetScreen) {
        _currentOperand = '0';
        _resetScreen = false;
      }

      if (!_currentOperand.contains('.')) {
        _currentOperand += '.';
      }
    });
  }

  void _handleOperation(_CalculatorOperation operation) {
    if (_operation != null && !_resetScreen) {
      _calculate();
    }

    setState(() {
      _operation = operation;
      _previousOperand = _currentOperand;
      _resetScreen = true;
    });
  }

  void _calculate() {
    if (_operation == null || _resetScreen) {
      return;
    }

    final previous = double.tryParse(_previousOperand);
    final current = double.tryParse(_currentOperand);
    if (previous == null || current == null) {
      return;
    }

    final operation = _operation!;
    late final double result;
    if (operation == _CalculatorOperation.divide && current == 0) {
      setState(() {
        _currentOperand = 'Error';
        _operation = null;
        _previousOperand = '';
        _resetScreen = true;
      });
      return;
    }

    switch (operation) {
      case _CalculatorOperation.add:
        result = previous + current;
      case _CalculatorOperation.subtract:
        result = previous - current;
      case _CalculatorOperation.multiply:
        result = previous * current;
      case _CalculatorOperation.divide:
        result = previous / current;
    }

    setState(() {
      _currentOperand = _normalizeResult(result);
      _operation = null;
      _previousOperand = '';
      _resetScreen = true;
    });
  }

  void _clearAll() {
    setState(() {
      _currentOperand = '0';
      _previousOperand = '';
      _operation = null;
      _resetScreen = false;
    });
  }

  void _backspace() {
    if (_resetScreen || _currentOperand == 'Error') {
      return;
    }

    setState(() {
      if (_currentOperand.length <= 1 ||
          (_currentOperand.length == 2 && _currentOperand.startsWith('-'))) {
        _currentOperand = '0';
      } else {
        _currentOperand = _currentOperand.substring(
          0,
          _currentOperand.length - 1,
        );
      }
    });
  }

  void _toggleSign() {
    if (_currentOperand == '0' || _currentOperand == 'Error') {
      return;
    }

    setState(() {
      if (_currentOperand.startsWith('-')) {
        _currentOperand = _currentOperand.substring(1);
      } else {
        _currentOperand = '-$_currentOperand';
      }
    });
  }

  String _normalizeResult(double result) {
    if (result.isNaN || result.isInfinite) {
      return 'Error';
    }

    final rounded = (result * 1e12).roundToDouble() / 1e12;
    if (rounded == rounded.truncateToDouble()) {
      return rounded.toInt().toString();
    }

    return rounded.toStringAsFixed(12).replaceFirst(RegExp(r'\.?0+$'), '');
  }

  String _formatNumber(String value) {
    if (value == 'Error') {
      return value;
    }

    final endsWithDecimal = value.endsWith('.');
    final parts = value.split('.');
    final integerPart = parts.first;
    final decimalPart = parts.length > 1 ? parts[1] : '';
    final sign = integerPart.startsWith('-') ? '-' : '';
    final unsignedInteger = integerPart.replaceFirst('-', '');
    final parsedInteger = int.tryParse(unsignedInteger);
    final formattedInteger = parsedInteger == null
        ? integerPart
        : '$sign${NumberFormat.decimalPattern().format(parsedInteger)}';

    if (endsWithDecimal) {
      return '$formattedInteger.';
    }

    if (decimalPart.isNotEmpty) {
      return '$formattedInteger.$decimalPart';
    }

    return formattedInteger;
  }

  String _displayOperationSymbol(_CalculatorOperation operation) {
    switch (operation) {
      case _CalculatorOperation.add:
        return '+';
      case _CalculatorOperation.subtract:
        return '−';
      case _CalculatorOperation.multiply:
        return '×';
      case _CalculatorOperation.divide:
        return '÷';
    }
  }

  double _displayFontSize() {
    final length = _formatNumber(_currentOperand).length;
    if (length > 11) {
      return 34;
    }
    if (length > 7) {
      return 44;
    }
    return 58;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final availableWidth = constraints.maxWidth;
        final compact = availableWidth < 380 || constraints.maxHeight < 560;

        return ListView(
          padding: EdgeInsets.fromLTRB(16, compact ? 8 : 18, 16, 16),
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 390),
                child: _buildCalculatorShell(context, compact: compact),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildCalculatorShell(BuildContext context, {required bool compact}) {
    final shellRadius = BorderRadius.circular(compact ? 30 : 40);

    return GlassContainer(
      borderRadius: shellRadius,
      blur: 30,
      borderOpacity: 0.08,
      innerBorderOpacity: 0.08,
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xE51C1C26),
          Color(0xD912121A),
        ],
      ),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.42),
          blurRadius: 44,
          offset: const Offset(0, 28),
        ),
      ],
      padding: EdgeInsets.all(compact ? 14 : 28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildDisplay(compact: compact),
          SizedBox(height: compact ? 10 : 24),
          _buildButtonRows(compact: compact),
        ],
      ),
    );
  }

  Widget _buildDisplay({required bool compact}) {
    final historyText = _operation == null
        ? ''
        : '${_formatNumber(_previousOperand)} ${_displayOperationSymbol(_operation!)}';

    return SizedBox(
      height: compact ? 78 : 140,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 150),
            child: Text(
              historyText,
              key: ValueKey<String>(historyText),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: const Color(0xFFF5F5F7).withValues(alpha: 0.45),
                fontSize: compact ? 14 : 17,
                fontWeight: FontWeight.w300,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _formatNumber(_currentOperand),
            key: const ValueKey<String>('calculatorCurrentValue'),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.right,
            style: TextStyle(
              color: const Color(0xFFF5F5F7),
              fontSize:
                  compact ? _displayFontSize() * 0.72 : _displayFontSize(),
              height: 1.05,
              fontWeight: FontWeight.w200,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildButtonRows({required bool compact}) {
    final rows = [
      [
        _CalculatorButtonData.utility('AC', _clearAll),
        _CalculatorButtonData.utility('±', _toggleSign),
        _CalculatorButtonData.operator(
          '÷',
          _CalculatorOperation.divide,
          () => _handleOperation(_CalculatorOperation.divide),
        ),
        _CalculatorButtonData.utility('⌫', _backspace),
      ],
      [
        _CalculatorButtonData.number('7', () => _appendNumber('7')),
        _CalculatorButtonData.number('8', () => _appendNumber('8')),
        _CalculatorButtonData.number('9', () => _appendNumber('9')),
        _CalculatorButtonData.operator(
          '×',
          _CalculatorOperation.multiply,
          () => _handleOperation(_CalculatorOperation.multiply),
        ),
      ],
      [
        _CalculatorButtonData.number('4', () => _appendNumber('4')),
        _CalculatorButtonData.number('5', () => _appendNumber('5')),
        _CalculatorButtonData.number('6', () => _appendNumber('6')),
        _CalculatorButtonData.operator(
          '−',
          _CalculatorOperation.subtract,
          () => _handleOperation(_CalculatorOperation.subtract),
        ),
      ],
      [
        _CalculatorButtonData.number('1', () => _appendNumber('1')),
        _CalculatorButtonData.number('2', () => _appendNumber('2')),
        _CalculatorButtonData.number('3', () => _appendNumber('3')),
        _CalculatorButtonData.operator(
          '+',
          _CalculatorOperation.add,
          () => _handleOperation(_CalculatorOperation.add),
        ),
      ],
      [
        _CalculatorButtonData.number('0', () => _appendNumber('0')),
        _CalculatorButtonData.number('.', _appendDecimal),
        _CalculatorButtonData.equal('=', _calculate, flex: 2),
      ],
    ];

    return Column(
      children: [
        for (var rowIndex = 0; rowIndex < rows.length; rowIndex++) ...[
          Row(
            children: [
              for (var index = 0; index < rows[rowIndex].length; index++) ...[
                Expanded(
                  flex: rows[rowIndex][index].flex,
                  child: _CalculatorButton(
                    data: rows[rowIndex][index],
                    active: rows[rowIndex][index].operation != null &&
                        rows[rowIndex][index].operation == _operation,
                    compact: compact,
                  ),
                ),
                if (index < rows[rowIndex].length - 1)
                  SizedBox(width: compact ? 8 : 15),
              ],
            ],
          ),
          if (rowIndex < rows.length - 1) SizedBox(height: compact ? 8 : 15),
        ],
      ],
    );
  }
}

class _CalculatorButtonData {
  const _CalculatorButtonData({
    required this.label,
    required this.type,
    required this.onPressed,
    this.operation,
    this.flex = 1,
  });

  factory _CalculatorButtonData.number(String label, VoidCallback onPressed) {
    return _CalculatorButtonData(
      label: label,
      type: _CalculatorButtonType.number,
      onPressed: onPressed,
    );
  }

  factory _CalculatorButtonData.utility(String label, VoidCallback onPressed) {
    return _CalculatorButtonData(
      label: label,
      type: _CalculatorButtonType.utility,
      onPressed: onPressed,
    );
  }

  factory _CalculatorButtonData.operator(
    String label,
    _CalculatorOperation operation,
    VoidCallback onPressed,
  ) {
    return _CalculatorButtonData(
      label: label,
      type: _CalculatorButtonType.operator,
      operation: operation,
      onPressed: onPressed,
    );
  }

  factory _CalculatorButtonData.equal(
    String label,
    VoidCallback onPressed, {
    int flex = 1,
  }) {
    return _CalculatorButtonData(
      label: label,
      type: _CalculatorButtonType.equal,
      onPressed: onPressed,
      flex: flex,
    );
  }

  final String label;
  final _CalculatorButtonType type;
  final VoidCallback onPressed;
  final _CalculatorOperation? operation;
  final int flex;
}

class _CalculatorButton extends StatelessWidget {
  const _CalculatorButton({
    required this.data,
    required this.active,
    required this.compact,
  });

  final _CalculatorButtonData data;
  final bool active;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final accent = const Color(0xFFFF9F0A);
    final resolvedStyle = _styleFor(accent);
    final radius = BorderRadius.circular(compact ? 19 : 22);

    return SizedBox(
      height: compact ? 42 : 66,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: resolvedStyle.background,
          borderRadius: radius,
          border: Border.all(color: resolvedStyle.border),
          boxShadow:
              resolvedStyle.shadow == null ? null : [resolvedStyle.shadow!],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: radius,
            onTap: data.onPressed,
            child: Center(
              child: Text(
                data.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: resolvedStyle.foreground,
                  fontSize: compact ? 18 : 24,
                  fontWeight: data.type == _CalculatorButtonType.equal
                      ? FontWeight.w600
                      : FontWeight.w300,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  _CalculatorButtonStyle _styleFor(Color accent) {
    switch (data.type) {
      case _CalculatorButtonType.number:
        return _CalculatorButtonStyle(
          background: Colors.white.withValues(alpha: 0.035),
          foreground: const Color(0xFFF5F5F7),
          border: Colors.white.withValues(alpha: 0.025),
        );
      case _CalculatorButtonType.utility:
        return _CalculatorButtonStyle(
          background: Colors.white.withValues(alpha: 0.08),
          foreground: const Color(0xFFD1D1D6),
          border: Colors.white.withValues(alpha: 0.035),
        );
      case _CalculatorButtonType.operator:
        final activeBackground = active ? accent : Colors.transparent;
        return _CalculatorButtonStyle(
          background: activeBackground,
          foreground: active ? Colors.white : accent,
          border: accent.withValues(alpha: 0.42),
          shadow: active
              ? BoxShadow(
                  color: accent.withValues(alpha: 0.34),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                )
              : null,
        );
      case _CalculatorButtonType.equal:
        return _CalculatorButtonStyle(
          background: accent,
          foreground: Colors.white,
          border: Colors.transparent,
          shadow: BoxShadow(
            color: accent.withValues(alpha: 0.28),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        );
    }
  }
}

class _CalculatorButtonStyle {
  const _CalculatorButtonStyle({
    required this.background,
    required this.foreground,
    required this.border,
    this.shadow,
  });

  final Color background;
  final Color foreground;
  final Color border;
  final BoxShadow? shadow;
}

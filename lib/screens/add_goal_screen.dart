import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../models/goal.dart';
import '../providers/goal_providers.dart';
import '../providers/user_providers.dart';
import '../widgets/findo_button.dart';

class AddGoalScreen extends ConsumerStatefulWidget {
  final Goal? existing;

  const AddGoalScreen({super.key, this.existing});

  @override
  ConsumerState<AddGoalScreen> createState() => _AddGoalScreenState();
}

class _AddGoalScreenState extends ConsumerState<AddGoalScreen> {
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();

  String? _titleError;
  String? _amountError;

  DateTime? _selectedDeadline;

  IconData _selectedIcon = Icons.star;
  Color _selectedColor = const Color(0xFF4CAF50);

  final List<IconData> _icons = [
    Icons.star,
    Icons.phone_android,
    Icons.flight,
    Icons.directions_car,
    Icons.home,
    Icons.school,
    Icons.favorite,
    Icons.savings,
  ];

  final List<Color> _colors = [
    const Color(0xFF4CAF50),
    const Color(0xFF2196F3),
    const Color(0xFFFF9800),
    const Color(0xFF9C27B0),
    const Color(0xFFFF5252),
    const Color(0xFF00BCD4),
  ];

  @override
  void initState() {
    super.initState();
    final t = widget.existing;
    if (t != null) {
      _titleController.text = t.title;
      _amountController.text = t.targetAmount.toStringAsFixed(2);
      _selectedIcon = t.icon;
      _selectedColor = t.color;
      _selectedDeadline = t.deadline;
    }

    _titleController.addListener(_onInputChanged);
    _amountController.addListener(_onInputChanged);
  }

  void _onInputChanged() {
    setState(() {});
  }

  @override
  void dispose() {
    _titleController.removeListener(_onInputChanged);
    _amountController.removeListener(_onInputChanged);
    _titleController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDeadline ?? DateTime.now().add(const Duration(days: 30)),
      firstDate: DateTime.now(),
      lastDate: DateTime(2040),
      builder: (ctx, child) {
        return Theme(
          data: ThemeData.dark().copyWith(
            colorScheme: const ColorScheme.dark(
              primary: Color(0xFF4CAF50),
              surface: Color(0xFF1A1A1A),
            ),
            dialogTheme: const DialogThemeData(backgroundColor: Color(0xFF1A1A1A)),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        _selectedDeadline = picked;
      });
    }
  }

  void _save() async {
    setState(() {
      _titleError = null;
      _amountError = null;
    });

    final title = _titleController.text.trim();
    final amountText = _amountController.text.replaceAll(',', '.');
    final amount = double.tryParse(amountText) ?? 0.0;

    bool hasError = false;

    if (title.length < 2) {
      _titleError = 'Insira um título válido';
      hasError = true;
    }
    if (amount <= 0) {
      _amountError = 'Insira um valor maior que zero';
      hasError = true;
    }

    if (hasError) return;

    final userId = ref.read(currentUserIdProvider) ?? '';

    final goal = Goal(
      id: widget.existing?.id ?? const Uuid().v4(),
      userId: widget.existing?.userId ?? userId,
      title: title,
      targetAmount: amount,
      savedAmount: widget.existing?.savedAmount ?? 0.0,
      icon: _selectedIcon,
      color: _selectedColor,
      deadline: _selectedDeadline,
    );

    final repo = ref.read(goalRepositoryProvider);
    if (widget.existing != null) {
      await repo.update(goal);
    } else {
      await repo.insert(goal);
    }

    ref.invalidate(goalListProvider);

    if (mounted) {
      Navigator.pop(context);
    }
  }

  bool _isFormValid() {
    final title = _titleController.text.trim();
    final amountText = _amountController.text.replaceAll(',', '.');
    final amount = double.tryParse(amountText) ?? 0.0;
    return title.length >= 2 && amount > 0;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D0D),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0D0D0D),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          widget.existing != null ? 'Editar meta' : 'Nova meta',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildLabel('Título'),
              _buildInput(
                controller: _titleController,
                hint: 'Ex.: Comprar um carro',
                errorText: _titleError,
              ),

              const SizedBox(height: 20),
              _buildLabel('Valor alvo'),
              _buildInput(
                controller: _amountController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                hint: '0.00',
                errorText: _amountError,
              ),

              const SizedBox(height: 20),
              _buildLabel('Ícone'),
              _buildIconSelector(),

              const SizedBox(height: 20),
              _buildLabel('Cor'),
              _buildColorSelector(),

              const SizedBox(height: 20),
              _buildLabel('Data limite (opcional)'),
              _buildDateField(),

              const SizedBox(height: 36),
              FindoButton(
                label: 'Salvar',
                onPressed: _isFormValid() ? _save : null,
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: const TextStyle(
          color: Color(0xFFBBBBBB),
          fontSize: 13,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildInput({
    required TextEditingController controller,
    String? hint,
    TextInputType? keyboardType,
    String? errorText,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFF1A1A1A),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: errorText != null ? const Color(0xFFFF5252) : const Color(0xFF2A2A2A)),
          ),
          child: TextField(
            controller: controller,
            keyboardType: keyboardType,
            style: const TextStyle(color: Colors.white, fontSize: 15),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: const TextStyle(color: Color(0xFF555555), fontSize: 14),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            ),
          ),
        ),
        if (errorText != null)
          Padding(
            padding: const EdgeInsets.only(top: 6, left: 4),
            child: Text(
              errorText,
              style: const TextStyle(color: Color(0xFFFF5252), fontSize: 12),
            ),
          ),
      ],
    );
  }

  Widget _buildIconSelector() {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF2A2A2A)),
      ),
      padding: const EdgeInsets.all(12),
      child: Wrap(
        spacing: 12,
        runSpacing: 12,
        children: _icons.map((icon) {
          final isSelected = icon == _selectedIcon;
          return GestureDetector(
            onTap: () => setState(() => _selectedIcon = icon),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: isSelected ? _selectedColor.withValues(alpha: 0.2) : Colors.transparent,
                shape: BoxShape.circle,
                border: Border.all(color: isSelected ? _selectedColor : Colors.transparent),
              ),
              child: Icon(icon, color: isSelected ? _selectedColor : const Color(0xFF888888)),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildColorSelector() {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF2A2A2A)),
      ),
      padding: const EdgeInsets.all(12),
      child: Wrap(
        spacing: 12,
        runSpacing: 12,
        children: _colors.map((color) {
          final isSelected = color == _selectedColor;
          return GestureDetector(
            onTap: () => setState(() => _selectedColor = color),
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                border: Border.all(color: isSelected ? Colors.white : Colors.transparent, width: 2),
              ),
              child: isSelected ? const Icon(Icons.check, color: Colors.white, size: 20) : null,
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildDateField() {
    return GestureDetector(
      onTap: _pickDate,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: const Color(0xFF1A1A1A),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFF2A2A2A)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              _selectedDeadline != null
                  ? '${_selectedDeadline!.day.toString().padLeft(2, '0')}/${_selectedDeadline!.month.toString().padLeft(2, '0')}/${_selectedDeadline!.year}'
                  : 'Sem data limite',
              style: const TextStyle(color: Colors.white, fontSize: 15),
            ),
            const Icon(Icons.calendar_today_outlined, color: Color(0xFF888888), size: 18),
          ],
        ),
      ),
    );
  }
}

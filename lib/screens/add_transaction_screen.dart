import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../widgets/findo_button.dart';
import '../models/transaction.dart';
import '../providers/transaction_providers.dart';
import '../providers/user_providers.dart';
import '../utils/currency_formatter.dart';

class AddTransactionScreen extends ConsumerStatefulWidget {
  final bool isReceita;
  final Transaction? existing;

  const AddTransactionScreen({
    super.key,
    required this.isReceita,
    this.existing,
  });

  @override
  ConsumerState<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends ConsumerState<AddTransactionScreen> {
  final _valorController = TextEditingController();
  final _descricaoController = TextEditingController();
  String? _selectedCategory;
  late DateTime _selectedDate;

  String? _valorError;
  String? _descricaoError;
  String? _categoryError;

  late List<TransactionCategory> _categories;

  @override
  void initState() {
    super.initState();
    _categories = widget.isReceita
        ? [TransactionCategory.salary, TransactionCategory.freelance, TransactionCategory.investments, TransactionCategory.gift, TransactionCategory.other]
        : [TransactionCategory.food, TransactionCategory.transport, TransactionCategory.leisure, TransactionCategory.education, TransactionCategory.health, TransactionCategory.housing, TransactionCategory.other];

    final t = widget.existing;
    if (t != null) {
      _valorController.text = t.amount.toStringAsFixed(2);
      _descricaoController.text = t.title;
      _selectedCategory = t.category.name;
      _selectedDate = t.date;
    } else {
      _valorController.text = '';
      _selectedDate = DateTime.now();
    }

    _valorController.addListener(_onInputChanged);
    _descricaoController.addListener(_onInputChanged);
  }

  void _onInputChanged() {
    setState(() {});
  }

  @override
  void dispose() {
    _valorController.removeListener(_onInputChanged);
    _descricaoController.removeListener(_onInputChanged);
    _valorController.dispose();
    _descricaoController.dispose();
    super.dispose();
  }

  bool get _isReceita => widget.isReceita;
  Color get _accentColor => _isReceita ? const Color(0xFF4CAF50) : const Color(0xFFFF5252);
  IconData get _arrowIcon => _isReceita ? Icons.arrow_upward : Icons.arrow_downward;
  String get _title => _isReceita ? 'Nova receita' : 'Nova despesa';

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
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
        _selectedDate = picked;
      });
    }
  }

  void _save() async {
    setState(() {
      _valorError = null;
      _descricaoError = null;
      _categoryError = null;
    });

    final valorText = _valorController.text.replaceAll(',', '.');
    final valor = double.tryParse(valorText) ?? 0.0;
    final descricao = _descricaoController.text.trim();

    bool hasError = false;

    if (valor <= 0) {
      _valorError = 'Insira um valor maior que zero';
      hasError = true;
    }
    if (descricao.length < 2) {
      _descricaoError = 'A descrição deve ter pelo menos 2 caracteres';
      hasError = true;
    }
    if (_selectedCategory == null) {
      _categoryError = 'Selecione uma categoria';
      hasError = true;
    }

    if (hasError) {
      setState(() {});
      return;
    }

    final cat = TransactionCategory.values.firstWhere((e) => e.name == _selectedCategory);
    final type = widget.isReceita ? TransactionType.income : TransactionType.expense;

    final userId = ref.read(currentUserIdProvider) ?? '';

    final transaction = Transaction(
      id: widget.existing?.id ?? const Uuid().v4(),
      userId: userId,
      title: descricao,
      type: type,
      category: cat,
      amount: valor,
      date: _selectedDate,
    );

    final repo = ref.read(transactionRepositoryProvider);
    if (widget.existing != null) {
      await repo.update(transaction);
    } else {
      await repo.insert(transaction);
    }

    ref.invalidate(transactionListProvider);
    ref.invalidate(totalBalanceProvider);
    ref.invalidate(monthSummaryProvider);
    ref.invalidate(expensesByCategoryProvider);

    if (mounted) {
      Navigator.pop(context);
    }
  }

  bool _isFormValid() {
    final valorText = _valorController.text.replaceAll(',', '.');
    final valor = double.tryParse(valorText) ?? 0.0;
    final descricao = _descricaoController.text.trim();

    return valor > 0 && descricao.length >= 2 && _selectedCategory != null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D0D),
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 20),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                  Expanded(
                    child: Center(
                      child: Text(
                        _title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 36),
                ],
              ),
            ),

            const SizedBox(height: 28),

            // Arrow icon circle
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: _accentColor.withValues(alpha: 0.15),
                shape: BoxShape.circle,
                border: Border.all(color: _accentColor, width: 2),
              ),
              child: Icon(_arrowIcon, color: _accentColor, size: 30),
            ),

            const SizedBox(height: 32),

            // Form
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildLabel('Valor'),
                    _buildInput(
                      controller: _valorController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      hint: '0.00',
                      errorText: _valorError,
                    ),

                    const SizedBox(height: 20),
                    _buildLabel('Categoria'),
                    _buildDropdown(),

                    const SizedBox(height: 20),
                    _buildLabel('Data'),
                    _buildDateField(),

                    const SizedBox(height: 20),
                    _buildLabel('Descrição'),
                    _buildInput(
                      controller: _descricaoController,
                      hint: _isReceita
                          ? 'Ex.: Salário, Freelance, etc.'
                          : 'Ex.: Almoço com amigos, Uber, etc.',
                      errorText: _descricaoError,
                    ),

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
          ],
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

  Widget _buildDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFF1A1A1A),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: _categoryError != null ? const Color(0xFFFF5252) : const Color(0xFF2A2A2A)),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              isExpanded: true,
              value: _selectedCategory,
              hint: const Text(
                'Selecione uma categoria',
                style: TextStyle(color: Color(0xFF555555), fontSize: 14),
              ),
              dropdownColor: const Color(0xFF1E1E1E),
              icon: const Icon(Icons.keyboard_arrow_down, color: Color(0xFF888888)),
              style: const TextStyle(color: Colors.white, fontSize: 15),
              items: _categories
                  .map((c) => DropdownMenuItem(value: c.name, child: Text(c.label)))
                  .toList(),
              onChanged: (val) => setState(() => _selectedCategory = val),
            ),
          ),
        ),
        if (_categoryError != null)
          Padding(
            padding: const EdgeInsets.only(top: 6, left: 4),
            child: Text(
              _categoryError!,
              style: const TextStyle(color: Color(0xFFFF5252), fontSize: 12),
            ),
          ),
      ],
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
              formatFullDate(_selectedDate),
              style: const TextStyle(color: Colors.white, fontSize: 15),
            ),
            const Icon(Icons.calendar_today_outlined, color: Color(0xFF888888), size: 18),
          ],
        ),
      ),
    );
  }
}

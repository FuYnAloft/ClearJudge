import 'package:dropdown_search/dropdown_search.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/bank_defs.dart';
import '../../pages/run/providers/test_cases_provider.dart';
import '../../providers/bank_config_provider.dart';
import '../../services/bank_service.dart';

class BankImportDialog extends StatefulWidget {
  const BankImportDialog({super.key});

  @override
  State<BankImportDialog> createState() => _BankImportDialogState();
}

class _BankImportDialogState extends State<BankImportDialog> {
  BankConfig? _selectedBank;
  RemoteProblem? _selectedProblem;

  List<RemoteProblem> _problemsList = [];
  bool _isLoadingIndex = false;
  String? _indexError;

  @override
  void initState() {
    super.initState();
    final provider = context.read<BankConfigProvider>();
    if (provider.configs.isNotEmpty) {
      // 默认加载第一个配置，不强制刷新（利用 Service 缓存）
      _loadBankIndex(provider.configs.first, forceRefresh: false);
    }
  }

  /// 加载题库索引数据的统一方法
  Future<void> _loadBankIndex(
    BankConfig bank, {
    required bool forceRefresh,
  }) async {
    setState(() {
      _selectedBank = bank;
      // 如果切换了题库，清空已选题目
      if (!_problemsList.contains(_selectedProblem)) {
        _selectedProblem = null;
      }
      _isLoadingIndex = true;
      _indexError = null;
    });

    try {
      // 调用 Service，由 Service 决定是读缓存还是读网络
      final problems = await BankService.fetchIndex(
        bank.url,
        forceRefresh: forceRefresh,
      );

      if (mounted) {
        setState(() {
          _problemsList = problems;
          _isLoadingIndex = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _problemsList = []; // 出错时清空列表
          _isLoadingIndex = false;
          _indexError = e.toString();
        });
      }
    }
  }

  Future<void> _onConfirm() async {
    if (_selectedBank == null || _selectedProblem == null) return;

    final nav = Navigator.of(context);
    final bankProvider = context.read<BankConfigProvider>();
    final casesProvider = context.read<TestCasesProvider>();

    try {
      // 简单的 Loading Dialog
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => const Center(child: CircularProgressIndicator()),
      );

      await bankProvider.fetchAndImportCases(
        config: _selectedBank!,
        problemId: _selectedProblem!.id,
        casesProvider: casesProvider,
      );

      if (mounted) {
        Navigator.pop(context); // Close Loading
        nav.pop(true); // Close Import Dialog
      }
    } catch (e) {
      if (mounted) {
        Navigator.pop(context); // Close Loading
        // 错误提示
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Import failed: $e'),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final configs = context.watch<BankConfigProvider>().configs;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        width: 500,
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Import from Problem Bank",
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 24),

            // 第一行：选择题库 + 刷新按钮
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<BankConfig>(
                    value: _selectedBank,
                    decoration: const InputDecoration(
                      labelText: "Select Bank",
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 12,
                      ),
                    ),
                    items: configs.map((config) {
                      return DropdownMenuItem(
                        value: config,
                        child: Text(config.name),
                      );
                    }).toList(),
                    onChanged: (bank) {
                      if (bank != null) {
                        _loadBankIndex(bank, forceRefresh: false);
                      }
                    },
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filledTonal(
                  onPressed: _selectedBank == null || _isLoadingIndex
                      ? null
                      : () =>
                            _loadBankIndex(_selectedBank!, forceRefresh: true),
                  icon: _isLoadingIndex
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.refresh),
                  tooltip: "Refresh Index",
                ),
              ],
            ),

            const SizedBox(height: 16),

            if (_indexError != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 16.0),
                child: Text(
                  "Error: $_indexError",
                  style: TextStyle(color: colorScheme.error, fontSize: 12),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),

            // 第二行:输入/搜索题目
            DropdownSearch<RemoteProblem>(
              items: (filter, infiniteScrollProps) async => _problemsList,
              enabled: !_isLoadingIndex && _problemsList.isNotEmpty,
              itemAsString: (RemoteProblem p) => "${p.id} ${p.title}",
              filterFn: (item, filter) => item.userFilter(filter),
              compareFn: (item1, item2) => item1.id == item2.id,

              selectedItem: _selectedProblem,
              onChanged: (RemoteProblem? data) {
                setState(() {
                  _selectedProblem = data;
                });
              },

              decoratorProps: DropDownDecoratorProps(
                decoration: InputDecoration(
                  labelText: "Select Problem",
                  hintText: "Type ID or Title...",
                  border: const OutlineInputBorder(),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  // 如果列表为空且没在加载,显示警告图标
                  suffixIcon:
                      (_problemsList.isEmpty &&
                          !_isLoadingIndex &&
                          _indexError == null)
                      ? const Icon(Icons.warning_amber, color: Colors.orange)
                      : null,
                ),
              ),

              popupProps: PopupProps.menu(
                showSearchBox: true,
                searchFieldProps: const TextFieldProps(
                  decoration: InputDecoration(
                    hintText: "Search...",
                    prefixIcon: Icon(Icons.search),
                  ),
                ),
                itemBuilder: (context, item, isDisabled, isSelected) {
                  return ListTile(
                    dense: true,
                    title: Text("${item.id}. ${item.title}"),
                    // 显示是否有测试用例的状态
                    trailing: item.hasCases
                        ? Icon(
                            Icons.check_circle,
                            size: 16,
                            color: colorScheme.primary,
                          )
                        : Icon(
                            Icons.cancel,
                            size: 16,
                            color: colorScheme.error,
                          ),
                    enabled: item.hasCases,
                    selected: isSelected,
                  );
                },
                emptyBuilder: (context, searchEntry) => const Center(
                  child: Padding(
                    padding: EdgeInsets.all(16.0),
                    child: Text("No problems found"),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 32),

            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Cancel"),
                ),
                const SizedBox(width: 12),
                FilledButton.icon(
                  onPressed:
                      (_selectedBank != null &&
                          _selectedProblem != null &&
                          !_isLoadingIndex)
                      ? _onConfirm
                      : null,
                  icon: const Icon(Icons.download),
                  label: const Text("Import"),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

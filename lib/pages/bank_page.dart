import 'package:clear_judge/generated/l10n.dart';
import 'package:flutter/material.dart';

class BankPage extends StatelessWidget {
  const BankPage({super.key});

  @override
  Widget build(BuildContext context) =>
      Center(child: Text(S.of(context).devBankPageNotImpl, textAlign: .center));
}

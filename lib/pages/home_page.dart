import 'package:clear_judge/widgets/expandable_card.dart';
import 'package:flutter/material.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ExpandableCard(
          titleBgColor: Colors.red,
          childBgColor: Colors.green,
          title: Row(
            children: [
              const Text(
                '点击展开/收起',
                style: TextStyle(color: Colors.white, fontSize: 18),
              ),
            ],
          ),
          child: Center(
            child: const Padding(
              padding: EdgeInsets.all(16.0),
              child: Text(
                '这里是展开后的内容区域，可以放置更多的信息或者控件。',
                style: TextStyle(color: Colors.black, fontSize: 16),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

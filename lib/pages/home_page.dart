import 'package:flutter/material.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Home Page")),
      body: Center(
        child: ElevatedButton(
          onPressed: () {
            Navigator.of(
              context,
            ).push(MaterialPageRoute(builder: (context) => const DetailPage()));
          },
          child: const Text("Go to Detail Page"),
        ),
      ),
    );
  }
}

class DetailPage extends StatelessWidget {
  const DetailPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // 注意：这里的 AppBar 是页面内部的导航栏（带返回箭头），
      // 它会显示在我们的自定义 WindowTitleBar 下方。
      appBar: AppBar(
        title: const Text("Detail Page"),
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
      ),
      body: const Center(
        child: Text(
          "Look at the top, the custom window title bar didn't change!",
        ),
      ),
    );
  }
}

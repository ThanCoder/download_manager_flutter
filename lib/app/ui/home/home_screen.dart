import 'package:download_manager/app/ui/home/download_mangaer_page.dart';
import 'package:flutter/material.dart';
import 'package:download_manager/app/ui/home/home_page.dart';
import 'package:download_manager/app/ui/home/more_app.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final list = [HomePage(), DownloadMangaerPage(), MoreApp()];
  int index = 0;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // body: list[index],
      body: IndexedStack(index: index, children: list),
      bottomNavigationBar: BottomNavigationBar(
        selectedItemColor: Colors.blue,
        currentIndex: index,
        onTap: (value) {
          setState(() {
            index = value;
          });
        },
        items: [
          BottomNavigationBarItem(label: 'Home', icon: Icon(Icons.home)),
          BottomNavigationBarItem(
            label: 'Download Manager',
            icon: Icon(Icons.download),
          ),
          BottomNavigationBarItem(
            label: 'More',
            icon: Icon(Icons.grid_view_rounded),
          ),
        ],
      ),
    );
  }
}

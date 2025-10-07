import 'package:data/model/intro.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:style/strings.dart';

class IntroViewModel with ChangeNotifier {
  final PageController _pageController = PageController();
  final List<Intro> _introList = [
    Intro(
      title: AppText.on_board_title_1,
      description: AppText.on_board_desc_1,
      image: AppText.on_board_image_1,
    ),
    Intro(
      title: AppText.on_board_title_2,
      description: AppText.on_board_desc_2,
      image: AppText.on_board_image_2,
    ),
    Intro(
      title: AppText.on_board_title_3,
      description: AppText.on_board_desc_3,
      image: AppText.on_board_image_3,
    ),
    Intro(
      title: AppText.on_board_title_4,
      description: AppText.on_board_desc_4,
      image: AppText.on_board_image_4,
    ),
  ];
  int _currentIndex = 0;

  List<Intro> get introList => _introList;
  PageController get pageController => _pageController;
  int get currentIndex => _currentIndex;

  void setCurrentIndex(int newIndex) {
    _currentIndex = newIndex;
    notifyListeners();
  }

  void skipIntro() {
    setCurrentIndex(_introList.length - 1);
    _pageController.jumpToPage(_currentIndex);
  }
}

final introViewModelProvider = ChangeNotifierProvider<IntroViewModel>(
      (ref) => IntroViewModel(),
);
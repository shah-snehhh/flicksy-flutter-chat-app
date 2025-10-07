import 'package:app/flow/app_routes.dart';
import 'package:data/preferences/app_preferences.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:style/colors.dart';
import 'package:style/strings.dart';

import 'intro_view_model.dart';

class IntroScreen extends ConsumerStatefulWidget {
  const IntroScreen({super.key});

  @override
  ConsumerState<IntroScreen> createState() => IntroScreenState();
}

class IntroScreenState extends ConsumerState<IntroScreen> {
  @override
  void initState() {
    super.initState();
    checkNavigation();
  }

  void checkNavigation() async {
    final isOnboard = await PrefManager().getOnboardStatus();
    if (isOnboard) {
      context.go(AppRoutes.login);
    }
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = ref.watch(introViewModelProvider);
    return Scaffold(
      backgroundColor: AppColors.secondaryBackgroundColor.shade50,
      appBar: AppBar(
        backgroundColor: AppColors.secondaryBackgroundColor.shade50,
        actions: [
          viewModel.currentIndex < viewModel.introList.length - 1
              ? TextButton(
                onPressed: viewModel.skipIntro,
                child: Text(
                  AppText.on_board_skip_btn,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: AppColors.primaryColor,
                  ),
                ),
              )
              : Container(),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            Expanded(
              child: PageView.builder(
                controller: viewModel.pageController,
                scrollDirection: Axis.horizontal,
                itemCount: viewModel.introList.length,
                onPageChanged: (index) {
                  viewModel.setCurrentIndex(index);
                },
                itemBuilder: (context, index) {
                  return Column(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      Text(
                        viewModel.introList[index].title,
                        style: Theme.of(
                          context,
                        ).textTheme.headlineMedium?.copyWith(
                          color: AppColors.primaryColor,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      Image.asset(
                        viewModel.introList[index].image,
                        fit: BoxFit.fill,
                      ),
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Text(
                          viewModel.introList[index].description,
                          style: Theme.of(context).textTheme.bodyLarge
                              ?.copyWith(color: AppColors.primaryColor),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children:
                    viewModel.currentIndex < viewModel.introList.length - 1
                        ? List.generate(
                          viewModel.introList.length,
                          (index) => Container(
                            margin: const EdgeInsets.all(4.0),
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color:
                                  viewModel.currentIndex == index
                                      ? AppColors.primaryColor
                                      : AppColors.primaryDisabledColor,
                            ),
                          ),
                        )
                        : [
                          Expanded(
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor:
                                    AppColors.secondaryBackgroundColor,
                                foregroundColor:
                                    AppColors.primaryForegroundColor,
                                shadowColor: AppColors.primaryShadowColor,
                                elevation: 4,
                              ),
                              onPressed: () async {
                                await PrefManager().setOnboardStatus(true);
                                context.go(AppRoutes.login);
                              },
                              child: Text(AppText.on_board_start_btn),
                            ),
                          ),
                        ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

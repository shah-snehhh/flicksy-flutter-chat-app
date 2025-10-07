import 'package:app/ui/screen/auth/login/login_screen.dart';
import 'package:app/ui/screen/auth/sign-up/sign_up_screen.dart';
import 'package:app/ui/screen/group/add/create_group_screen.dart';
import 'package:app/ui/screen/group/chat/group_chat_screen.dart';
import 'package:app/ui/screen/group/detail/group_detail_screen.dart';
import 'package:app/ui/screen/group/list/group_screen.dart';
import 'package:app/ui/screen/home/chat/user_chat_screen.dart';
import 'package:app/ui/screen/home/home/home_screen.dart';
import 'package:app/ui/screen/home/users/user_list_screen.dart';
import 'package:app/ui/screen/intro/intro_screen.dart';
import 'package:app/ui/screen/profile/profile_screen.dart';
import 'package:app/ui/widget/home_bottom_bar.dart';
import 'package:data/model/user.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'app_routes.dart';

class AppRouter {
  GoRouter goRouter = GoRouter(
    initialLocation: AppRoutes.intro,
    routes: [
      GoRoute(
        path: AppRoutes.intro,
        builder: (context, state) => const IntroScreen(),
      ),
      GoRoute(
        path: AppRoutes.login,
        pageBuilder:
            (context, state) => CustomTransitionPage(
              key: state.pageKey,
              child: LoginScreen(),
              transitionsBuilder: (_, animation, _, child) {
                const begin = Offset(1.0, 0.0); // Slide from right
                const end = Offset.zero;
                const curve = Curves.easeInOut;

                final tween = Tween(
                  begin: begin,
                  end: end,
                ).chain(CurveTween(curve: curve));
                final offsetAnimation = animation.drive(tween);
                return SlideTransition(position: offsetAnimation, child: child);
              },
            ),
      ),
      GoRoute(
        path: AppRoutes.signUp,
        pageBuilder:
            (context, state) => CustomTransitionPage(
              key: state.pageKey,
              child: SignUpScreen(),
              transitionsBuilder: (_, animation, __, child) {
                const begin = Offset(-1.0, 0.0); // Slide from left
                const end = Offset.zero;
                const curve = Curves.easeInOut;

                final tween = Tween(
                  begin: begin,
                  end: end,
                ).chain(CurveTween(curve: curve));
                final offsetAnimation = animation.drive(tween);

                return SlideTransition(position: offsetAnimation, child: child);
              },
            ),
      ),

      StatefulShellRoute.indexedStack(
        builder:
            (context, state, navigationShell) =>
                HomeBottomBar(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            navigatorKey: GlobalKey<NavigatorState>(),
            routes: [
              GoRoute(
                path: AppRoutes.group,
                builder: (context, state) => GroupScreen(),
                routes: [],
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: GlobalKey<NavigatorState>(),
            routes: [
              GoRoute(
                path: AppRoutes.home,
                pageBuilder:
                    (context, state) => CustomTransitionPage(
                      key: state.pageKey,
                      child: HomeScreen(),
                      transitionsBuilder: (_, animation, _, child) {
                        return FadeTransition(opacity: animation, child: child);
                      },
                    ),
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: GlobalKey<NavigatorState>(),
            routes: [
              GoRoute(
                path: AppRoutes.profile,
                builder: (context, state) => ProfileScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.groupChat,
        builder: (context, state) => GroupChatScreen(id: state.extra as String),
        routes: [
          GoRoute(
            path: AppRoutes.groupDetail,
            builder: (context, state) => GroupDetailScreen(id: state.extra as String),
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.userList,
        builder: (context, state) => UserListScreen(),
        routes: [
          GoRoute(
            path: AppRoutes.groupCreate,
            builder:
                (context, state) =>
                    GroupCreateScreen(users: state.extra as List<UserAccount>),
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.chat,
        builder: (context, state) {
          final userId = (state.extra as Map<String, dynamic>)['userId'] as String?;
          final chatId = (state.extra as Map<String, dynamic>)['chatId'] as String?;
          if (userId == null || chatId == null) {
            throw Exception('userId and chatId are required');
          }
          return UserChatScreen(userId: userId, chatId: chatId);
        },
      ),
    ],
  );
}

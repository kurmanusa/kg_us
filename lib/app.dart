import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'features/auth/auth_state.dart';
import 'features/auth/login_screen.dart';
import 'features/feed/feed_screen.dart';
import 'features/chat/conversations_list_screen.dart';
import 'features/chat/chat_list_state.dart';
import 'features/classifieds/classifieds_screen.dart';
import 'features/directory/directory_screen.dart';
import 'features/profile/profile_screen.dart';
import 'common/repositories/user_repository.dart';
import 'common/repositories/follow_repository.dart';
import 'common/repositories/block_repository.dart';
import 'common/services/theme_service.dart';
import 'core/theme/app_colors.dart';

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final AuthState _authState = AuthState.instance;
  bool _isLoading = true;
  ThemeMode _themeMode = ThemeMode.light;

  @override
  void initState() {
    super.initState();
    UserRepository.instance.seedMockUsers();
    _authState.addListener(_onAuthChanged);
    _initAuth();
    _initFollows();
    _initBlocks();
    _initTheme();
  }

  Future<void> _initBlocks() async {
    await BlockRepository.instance.loadFromStorage();
  }

  Future<void> _initTheme() async {
    final themeMode = await ThemeService.instance.getThemeMode();
    if (mounted) {
      setState(() {
        _themeMode = themeMode;
      });
    }
  }

  Future<void> _initFollows() async {
    await FollowRepository.instance.loadFromStorage();
  }

  @override
  void dispose() {
    _authState.removeListener(_onAuthChanged);
    super.dispose();
  }

  void _onAuthChanged() {
    setState(() {});
  }

  Future<void> _initAuth() async {
    await _authState.loadFromStorage();
    if (mounted) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return MaterialApp(
        title: 'KG US',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          scaffoldBackgroundColor: AppColors.appBackgroundLight,
        ),
        home: const Scaffold(
          body: Center(
            child: CircularProgressIndicator(),
          ),
        ),
      );
    }

    final isAuthenticated = _authState.isAuthenticated;

    return MaterialApp(
      title: 'KG US',
      debugShowCheckedModeBanner: false,
      themeMode: _themeMode,
      theme: ThemeData(
        useMaterial3: true,
        visualDensity: const VisualDensity(horizontal: -1, vertical: -1),
        colorScheme: ColorScheme.light(
          primary: AppColors.accent,
          surface: AppColors.appBackgroundLight,
          onPrimary: Colors.white,
          onSurface: AppColors.textPrimary,
        ),
        scaffoldBackgroundColor: AppColors.appBackgroundLight,
        textTheme: const TextTheme(
          bodyLarge: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.normal,
            color: AppColors.textPrimary,
          ),
          bodyMedium: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.normal,
            color: AppColors.textPrimary,
          ),
          bodySmall: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.normal,
            color: AppColors.textSecondary,
          ),
          titleMedium: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        cardTheme: CardThemeData(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 0,
          color: AppColors.appBackgroundLight,
        ),
        dividerColor: AppColors.borderSubtle,
        listTileTheme: const ListTileThemeData(
          contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          minVerticalPadding: 0,
          horizontalTitleGap: 8,
        ),
        chipTheme: ChipThemeData(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 0),
          labelPadding: const EdgeInsets.symmetric(horizontal: 8),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.appBackgroundLight,
          foregroundColor: AppColors.textPrimary,
          elevation: 0,
          centerTitle: false,
          surfaceTintColor: Colors.transparent,
        ),
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: AppColors.borderSubtle),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: AppColors.borderSubtle),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: AppColors.accent, width: 2),
          ),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.accent,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.accent,
            side: const BorderSide(color: AppColors.borderSubtle),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          ),
        ),
      ),
      home: isAuthenticated ? const AppShell() : const LoginScreen(),
    );
  }
}

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _currentIndex = 0;
  late ChatListState _chatListState;
  final List<GlobalKey<NavigatorState>> _navigatorKeys = [
    GlobalKey<NavigatorState>(),
    GlobalKey<NavigatorState>(),
    GlobalKey<NavigatorState>(),
    GlobalKey<NavigatorState>(),
    GlobalKey<NavigatorState>(),
  ];
  final GlobalKey _conversationsListKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _chatListState = ChatListState.instance;
    _chatListState.addListener(_onChatListStateChanged);
    // Load chats and unread count
    _chatListState.loadChats();
    // Refresh unread count periodically
    _startPeriodicRefresh();
  }

  @override
  void dispose() {
    _chatListState.removeListener(_onChatListStateChanged);
    super.dispose();
  }

  void _onChatListStateChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  void _startPeriodicRefresh() {
    // Refresh every 10 seconds (more frequent for better UX)
    Future.delayed(const Duration(seconds: 10), () {
      if (mounted) {
        _chatListState.refreshUnreadCount();
        _startPeriodicRefresh();
      }
    });
  }

  // Method to refresh unread count (can be called from other screens)
  void refreshUnreadCount() {
    _chatListState.refreshUnreadCount();
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: [
          _buildNavigator(0, const FeedScreen()),
          _buildNavigator(1, ConversationsListScreen(
            refreshKey: _conversationsListKey,
            onMessagesUpdated: refreshUnreadCount,
            onMessagesRead: refreshUnreadCount,
          )),
          _buildNavigator(2, const ClassifiedsScreen()),
          _buildNavigator(3, const DirectoryScreen()),
          _buildNavigator(4, const ProfileScreen()),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) {
          if (index >= 0 && index < _navigatorKeys.length) {
            if (index == _currentIndex) {
              _navigatorKeys[index].currentState?.popUntil((route) => route.isFirst);
            } else {
              setState(() {
                _currentIndex = index;
              });
              // Refresh conversations when switching to messages tab (only if needed)
              if (index == 1) {
                // Only refresh unread count, don't reload full list if already cached
                _chatListState.refreshUnreadCount();
              }
            }
          }
        },
        backgroundColor: AppColors.appBackgroundLight,
        indicatorColor: AppColors.accent.withOpacity(0.1),
        height: 65,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysHide,
        destinations: [
          NavigationDestination(
            icon: Icon(Symbols.home, size: 26),
            selectedIcon: Icon(Symbols.home, size: 26, weight: 600),
            label: '',
          ),
          NavigationDestination(
            icon: _buildMessageIcon(Icons.mail_outlined),
            selectedIcon: _buildMessageIcon(Icons.mail),
            label: '',
          ),
          NavigationDestination(
            icon: Icon(Icons.local_offer_outlined, size: 26),
            selectedIcon: Icon(Icons.local_offer, size: 26),
            label: '',
          ),
          NavigationDestination(
            icon: Icon(Icons.storefront_outlined, size: 26),
            selectedIcon: Icon(Icons.storefront, size: 26),
            label: '',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline, size: 26),
            selectedIcon: Icon(Icons.person, size: 26),
            label: '',
          ),
        ],
      ),
    );
  }

  Widget _buildNavigator(int index, Widget screen) {
    return Navigator(
      key: _navigatorKeys[index],
      onGenerateRoute: (settings) {
        return MaterialPageRoute(
          builder: (context) => screen,
          settings: settings,
        );
      },
    );
  }

  Widget _buildMessageIcon(IconData iconData) {
    final unreadCount = _chatListState.totalUnreadCount;
    if (unreadCount > 0) {
      return Badge(
        label: Text(
          unreadCount > 99 ? '99+' : '$unreadCount',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 10,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.red,
        smallSize: unreadCount > 99 ? 18 : 16,
        child: Icon(iconData, size: 26),
      );
    }
    return Icon(iconData, size: 26);
  }
}

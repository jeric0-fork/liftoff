import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import '../app_link_handler.dart';
import '../hooks/stores.dart';
import '../stores/config_store.dart';
import '../util/extensions/brightness.dart';
import 'communities_tab.dart';
import 'create_post/create_post_fab.dart';
import 'home_tab.dart';
import 'profile_tab.dart';
import 'search_tab.dart';

class HomePage extends HookWidget {
  const HomePage({super.key});

  static const List<Widget> pages = [
    HomeTab(),
    CommunitiesTab(),
    SearchTab(),
    UserProfileTab(),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final currentTab = useState(0);
    final snackBarShowing = useState(false);
    final accStore = useAccountsStore();
    final sessionLimit = useStore((ConfigStore s) => s.sessionTimerMinutes);
    final lifecycle = useAppLifecycleState();
    final elapsedMinutes = useState(0);
    final dismissedAt = useState<int?>(null);
    final pausedAt = useRef<DateTime?>(null);

    useEffect(() {
      if (lifecycle == AppLifecycleState.paused ||
          lifecycle == AppLifecycleState.detached) {
        pausedAt.value ??= DateTime.now();
      } else if (lifecycle == AppLifecycleState.resumed &&
          pausedAt.value != null) {
        final away = DateTime.now().difference(pausedAt.value!);
        pausedAt.value = null;
        // Reset after 5+ minutes away so quick app switches keep the session count.
        if (away.inMinutes >= 5) {
          elapsedMinutes.value = 0;
          dismissedAt.value = null;
        }
      }
      return null;
    }, [lifecycle]);

    useEffect(() {
      if (sessionLimit <= 0) {
        elapsedMinutes.value = 0;
        dismissedAt.value = null;
        return null;
      }
      final timer = Timer.periodic(const Duration(minutes: 1), (_) {
        if (lifecycle == null || lifecycle == AppLifecycleState.resumed) {
          elapsedMinutes.value += 1;
        }
      });
      return timer.cancel;
    }, [sessionLimit, lifecycle]);

    // Track dismissedAt against elapsedMinutes so dismissing hides the current minute without disabling the timer.
    final showSessionMirror = sessionLimit > 0 &&
        elapsedMinutes.value >= sessionLimit &&
        dismissedAt.value != elapsedMinutes.value;

    useEffect(() {
      Future.microtask(
        () => SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle(
          systemNavigationBarColor: theme.scaffoldBackgroundColor,
          systemNavigationBarIconBrightness: theme.brightness.reverse,
        )),
      );

      return null;
    }, [theme.scaffoldBackgroundColor]);

    useEffect(() {
      accStore.checkNotifications(accStore.defaultUserData);

      return null;
    }, [accStore.defaultInstanceHost]);

    var tabCounter = 0;

    tabButton(IconData icon) {
      final tabNum = tabCounter++;

      return IconButton(
          icon: Icon(icon),
          color:
              tabNum == currentTab.value ? theme.colorScheme.secondary : null,
          onPressed: () async {
            currentTab.value = tabNum;
            await accStore.checkNotifications(accStore.defaultUserData);
          });
    }

    return Scaffold(
      extendBody: true,
      body: AppLinkHandler(Column(
        children: [
          if (showSessionMirror)
            SafeArea(
              bottom: false,
              child: Container(
                width: double.infinity,
                color: theme.colorScheme.surfaceContainerHighest,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${elapsedMinutes.value}m in this session',
                      style: theme.textTheme.bodySmall,
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, size: 16),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                      tooltip: 'Dismiss',
                      onPressed: () =>
                          dismissedAt.value = elapsedMinutes.value,
                    ),
                  ],
                ),
              ),
            ),
          Expanded(
            child: WillPopScope(
                onWillPop: () {
                  if (currentTab.value == 0 && !snackBarShowing.value) {
                    // show snackbar warning
                    snackBarShowing.value = true;
                    ScaffoldMessenger.of(context)
                        .showSnackBar(const SnackBar(
                          content: Text('Tap back again to leave'),
                        ))
                        .closed
                        .then((SnackBarClosedReason reason) =>
                            snackBarShowing.value = false);

                    return Future(() => false);
                  }
                  if (currentTab.value != 0) {
                    currentTab.value = 0;
                    return Future(() => false);
                  }

                  return Future(() => true);
                },
                child: IndexedStack(
                  index: currentTab.value,
                  children: pages,
                )),
          ),
          const SizedBox(height: kMinInteractiveDimension / 2),
        ],
      )),
      floatingActionButton: Platform.isAndroid ? const CreatePostFab() : null,
      floatingActionButtonLocation:
          Platform.isAndroid ? FloatingActionButtonLocation.centerDocked : null,
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
            boxShadow: [BoxShadow(color: Colors.black54, blurRadius: 10)]),
        child: BottomAppBar(
          shape: const CircularNotchedRectangle(),
          notchMargin: 7,
          child: SizedBox(
            height: 60,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                tabButton(Icons.home),
                tabButton(Icons.list),
                if (Platform.isAndroid) const SizedBox.shrink(),
                if (Platform.isAndroid) const SizedBox.shrink(),
                tabButton(Icons.search),
                tabButton(Icons.person),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:app_links/app_links.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import './util/goto.dart';

/// Wrapper widget that handles app links / universal links / deep links.
/// It currently supports:
/// - Communities
/// - Users
/// - Posts
///
/// The link format is the same as the web app, with liftoff:// as the scheme.
/// For example:
///  - liftoff://iusearchlinux.fyi/post/33195
///  - liftoff://programming.dev/c/programmer_humor
///  - liftoff://lemmy.world/u/zachatrocity
class AppLinkHandler extends HookWidget {
  AppLinkHandler(this.child, {super.key});

  final Widget child;
  final _appLinks = AppLinks();

  @override
  Widget build(BuildContext context) {
    useEffect(() {
      final sub = _appLinks.allUriLinkStream.listen((uri) {
        if (!context.mounted) return;
        if (uri.scheme != 'liftoff' && uri.scheme != 'lemmy') return;
        final host = uri.host.trim();
        if (host.isEmpty) return;
        final segments = uri.pathSegments;
        if (segments.length < 2) return;
        final operation = segments[0];
        final target = segments[1].trim();
        if (target.isEmpty) return;
        switch (operation) {
          case 'c':
            goToCommunity.byName(context, host, target);
            break;
          case 'u':
            goToUser.byName(context, host, target);
            break;
          case 'post':
            final postId = int.tryParse(target);
            if (postId != null) {
              goToPost(context, host, postId);
            }
            break;
          default:
          // not supported -- ignore it.
        }
      });
      return sub.cancel;
    }, const []);

    return child;
  }
}

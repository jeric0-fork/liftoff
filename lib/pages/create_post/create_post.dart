import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:lemmy_api_client/v3.dart';
import 'package:wc_form_validators/wc_form_validators.dart';

import '../../hooks/logged_in_action.dart';
import '../../hooks/stores.dart';
import '../../l10n/l10n.dart';
import '../../stores/accounts_store.dart';
import '../../stores/config_store.dart';
import '../../util/async_store_listener.dart';
import '../../util/extensions/spaced.dart';
import '../../util/mobx_provider.dart';
import '../../util/observer_consumers.dart';
import '../../util/text_color.dart';
import '../../widgets/editor/editor.dart';
import '../../widgets/markdown_mode_icon.dart';
import 'create_post_community_picker.dart';
import 'create_post_instance_picker.dart';
import 'create_post_store.dart';
import 'create_post_url_field.dart';

/// Modal for creating a post to some community in some instance
/// Pops the navigator stack with a [PostView]
class CreatePostPage extends HookWidget {
  const CreatePostPage({super.key});

  @override
  Widget build(BuildContext context) {
    final formKey = useMemoized(GlobalKey<FormState>.new);
    final loggedInAction = useLoggedInAction(
      useStore((CreatePostStore store) => store.instanceHost),
    );

    final editorController = useEditorController(
        instanceHost: context.read<CreatePostStore>().instanceHost,
        text: context.read<CreatePostStore>().body);
    final titleFocusNode = useFocusNode();
    final sendDelayEnabled =
        useStore((ConfigStore store) => store.sendDelayEnabled);
    final countdown = useState<int?>(null);
    final delayTimer = useRef<Timer?>(null);

    useEffect(() => () => delayTimer.value?.cancel(), const []);

    handleSubmit(UserData userData) async {
      if (!formKey.currentState!.validate()) return;
      if (!sendDelayEnabled) {
        await context.read<CreatePostStore>().submit(userData);
        return;
      }
      // 3-second countdown before submitting; Cancel restores draft.
      countdown.value = 3;
      delayTimer.value?.cancel();
      delayTimer.value = Timer.periodic(
        const Duration(seconds: 1),
        (timer) {
          final next = (countdown.value ?? 1) - 1;
          if (next <= 0) {
            timer.cancel();
            delayTimer.value = null;
            countdown.value = null;
            if (context.mounted) {
              context.read<CreatePostStore>().submit(userData);
            }
          } else {
            countdown.value = next;
          }
        },
      );
    }

    final title = ObserverBuilder<CreatePostStore>(
      builder: (context, store) => TextFormField(
        initialValue: store.title,
        focusNode: titleFocusNode,
        keyboardType: TextInputType.text,
        textCapitalization: TextCapitalization.sentences,
        textInputAction: TextInputAction.next,
        validator: Validators.required(L10n.of(context).required_field),
        onChanged: (title) => store.title = title,
        minLines: 1,
        maxLines: 2,
        decoration: InputDecoration(labelText: L10n.of(context).title),
      ),
    );

    final body = ObserverBuilder<CreatePostStore>(
      builder: (context, store) => Editor(
        controller: editorController,
        onChanged: (body) => store.body = body,
        labelText: L10n.of(context).body,
        fancy: store.showFancy,
      ),
    );

    return AsyncStoreListener<PostView>(
      asyncStore: context.read<CreatePostStore>().submitState,
      onSuccess: (context, data) {
        Navigator.of(context).pop(data);
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Create post'),
          actions: [
            ObserverBuilder<CreatePostStore>(
              builder: (context, store) => IconButton(
                icon: markdownModeIcon(fancy: store.showFancy),
                onPressed: () => store.showFancy = !store.showFancy,
              ),
            ),
          ],
        ),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Stack(
              children: [
                SafeArea(
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(5),
                    child: Form(
                      key: formKey,
                      child: Column(
                        children: [
                          if (!context
                              .read<CreatePostStore>()
                              .isEdit) ...const [
                            CreatePostInstancePicker(),
                            CreatePostCommunityPicker(),
                          ],
                          CreatePostUrlField(titleFocusNode),
                          title,
                          body,
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              ObserverBuilder<CreatePostStore>(
                                builder: (context, store) => GestureDetector(
                                  onTap: () => store.nsfw = !store.nsfw,
                                  child: Row(
                                    children: [
                                      Checkbox(
                                        value: store.nsfw,
                                        onChanged: (val) {
                                          if (val != null) store.nsfw = val;
                                        },
                                      ),
                                      Text(L10n.of(context).nsfw)
                                    ],
                                  ),
                                ),
                              ),
                              if (countdown.value != null)
                                TextButton(
                                  onPressed: () {
                                    delayTimer.value?.cancel();
                                    delayTimer.value = null;
                                    countdown.value = null;
                                  },
                                  child: const Text('Cancel'),
                                ),
                              ObserverBuilder<CreatePostStore>(
                                builder: (context, store) => FilledButton(
                                  onPressed: store.submitState.isLoading ||
                                          countdown.value != null
                                      ? () {}
                                      : loggedInAction(handleSubmit),
                                  child: store.submitState.isLoading
                                      ? SizedBox(
                                          width: 20,
                                          height: 20,
                                          child: CircularProgressIndicator
                                              .adaptive(
                                            valueColor:
                                                AlwaysStoppedAnimation<Color>(
                                                    textColorBasedOnBackground(
                                                        Theme.of(context)
                                                            .colorScheme
                                                            .primary)),
                                          ),
                                        )
                                      : Text(
                                          store.isEdit
                                              ? L10n.of(context).edit
                                              : L10n.of(context).post,
                                        ),
                                ),
                              )
                            ],
                          ),
                          EditorToolbar.safeArea,
                        ].spaced(6),
                      ),
                    ),
                  ),
                ),
                BottomSticky(
                  child: EditorToolbar(editorController),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static Route<PostView> route() => MaterialPageRoute(
        builder: (context) => MobxProvider(
          create: (context) => CreatePostStore(
            instanceHost: context.read<AccountsStore>().loggedInInstances.first,
          ),
          child: const CreatePostPage(),
        ),
        fullscreenDialog: true,
      );

  static Route<PostView> toCommunityRoute(CommunityView community) =>
      MaterialPageRoute(
        builder: (context) => MobxProvider(
          create: (context) => CreatePostStore(
            instanceHost: community.instanceHost,
            selectedCommunity: community,
          ),
          child: const CreatePostPage(),
        ),
        fullscreenDialog: true,
      );

  static Route<PostView> editRoute(Post post) => MaterialPageRoute(
        builder: (context) => MobxProvider(
          create: (context) => CreatePostStore(
            instanceHost: post.instanceHost,
            postToEdit: post,
          ),
          child: const CreatePostPage(),
        ),
        fullscreenDialog: true,
      );
}

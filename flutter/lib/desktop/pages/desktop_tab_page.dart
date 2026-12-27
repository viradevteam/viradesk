import 'package:flutter/material.dart';
import 'package:flutter/material.dart' as material;
import 'package:flutter_hbb/common.dart';
import 'package:flutter_hbb/common/widgets/malidesk_brand.dart';
import 'package:flutter_hbb/consts.dart';
import 'package:flutter_hbb/desktop/pages/desktop_home_page.dart';
import 'package:flutter_hbb/desktop/pages/desktop_setting_page.dart';
import 'package:flutter_hbb/desktop/widgets/tabbar_widget.dart';
import 'package:flutter_hbb/models/platform_model.dart';
import 'package:flutter_hbb/models/state_model.dart';
import 'package:get/get.dart';
import 'package:window_manager/window_manager.dart';
// import 'package:flutter/services.dart';

import '../../common/shared_state.dart';

class DesktopTabPage extends StatefulWidget {
  const DesktopTabPage({Key? key}) : super(key: key);

  @override
  State<DesktopTabPage> createState() => _DesktopTabPageState();

  static DialogRoute<void>? _settingsRoute;

  static void closeSettings() {
    final route = _settingsRoute;
    if (route == null) return;
    _settingsRoute = null;
    final navigator = route.navigator;
    if (navigator != null && route.isActive) {
      if (route.isCurrent) {
        navigator.pop();
      } else {
        navigator.removeRoute(route);
      }
    }
  }

  static void onAddSetting(
      {SettingsTabKey initialPage = SettingsTabKey.general}) {
    try {
      if (_settingsRoute?.isActive == true) return;
      final navigator = globalKey.currentState;
      if (navigator == null) return;
      FocusManager.instance.primaryFocus?.unfocus();

      if (bind.isIncomingOnly()) {
        windowManager.setSize(getIncomingOnlySettingsSize());
        setResizable(true);
      }

      final route = DialogRoute<void>(
        context: navigator.context,
        barrierDismissible: true,
        barrierColor: Colors.black.withOpacity(.45),
        barrierLabel: translate('Close'),
        builder: (context) {
          final size = MediaQuery.of(context).size;
          return maliTheme(
            context,
            material.Dialog(
              insetPadding: const EdgeInsets.all(20),
              clipBehavior: Clip.antiAlias,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18)),
              child: SizedBox(
                width: size.width - 40 < 1000 ? size.width - 40 : 1000,
                height: size.height - 40 < 760 ? size.height - 40 : 760,
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 18, vertical: 12),
                      color: Theme.of(context).colorScheme.background,
                      child: Row(
                        children: [
                          const MaliIcon('settings', size: 28),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'تنظیمات ریموت',
                              style: TextStyle(
                                fontFamily: 'Vazirmatn',
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: Theme.of(context)
                                    .textTheme
                                    .titleLarge
                                    ?.color,
                              ),
                            ),
                          ),
                          TextButton.icon(
                            onPressed: closeSettings,
                            icon: const Icon(Icons.close_rounded, size: 20),
                            label: const Text('خروج از تنظیمات'),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: DesktopSettingPage(
                        key: const ValueKey(kTabLabelSettingPage),
                        initialTabkey: initialPage,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      );
      _settingsRoute = route;
      navigator.push(route).whenComplete(() {
        if (identical(_settingsRoute, route)) _settingsRoute = null;
        if (bind.isIncomingOnly()) {
          windowManager.setSize(getIncomingOnlyHomeSize());
          setResizable(false);
        }
      });
    } catch (e) {
      _settingsRoute = null;
      debugPrintStack(label: '$e');
    }
  }
}

class _DesktopTabPageState extends State<DesktopTabPage> {
  final tabController = DesktopTabController(tabType: DesktopTabType.main);

  _DesktopTabPageState() {
    RemoteCountState.init();
    Get.put<DesktopTabController>(tabController);
    tabController.add(TabInfo(
        key: kTabLabelHomePage,
        label: kTabLabelHomePage,
        selectedIcon: Icons.home_sharp,
        unselectedIcon: Icons.home_outlined,
        closable: false,
        page: DesktopHomePage(
          key: const ValueKey(kTabLabelHomePage),
        )));
    if (bind.isIncomingOnly()) {
      tabController.onSelected = (key) {
        if (key == kTabLabelHomePage) {
          windowManager.setSize(getIncomingOnlyHomeSize());
          setResizable(false);
        } else {
          windowManager.setSize(getIncomingOnlySettingsSize());
          setResizable(true);
        }
      };
    }
  }

  @override
  void initState() {
    super.initState();
    // HardwareKeyboard.instance.addHandler(_handleKeyEvent);
  }

  /*
  bool _handleKeyEvent(KeyEvent event) {
    if (!mouseIn && event is KeyDownEvent) {
      print('key down: ${event.logicalKey}');
      shouldBeBlocked(_block, canBeBlocked);
    }
    return false; // allow it to propagate
  }
  */

  @override
  void dispose() {
    // HardwareKeyboard.instance.removeHandler(_handleKeyEvent);
    Get.delete<DesktopTabController>();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tabWidget = Container(
        child: Scaffold(
            backgroundColor: Theme.of(context).colorScheme.background,
            body: DesktopTab(
              controller: tabController,
              tail: Offstage(
                offstage: bind.isIncomingOnly() || bind.isDisableSettings(),
                child: ActionIcon(
                  message: 'Settings',
                  icon: IconFont.menu,
                  onTap: DesktopTabPage.onAddSetting,
                  isClose: false,
                ),
              ),
            )));
    return isMacOS || kUseCompatibleUiMode
        ? tabWidget
        : Obx(
            () => DragToResizeArea(
              resizeEdgeSize: stateGlobal.resizeEdgeSize.value,
              enableResizeEdges: windowManagerEnableResizeEdges,
              child: tabWidget,
            ),
          );
  }
}

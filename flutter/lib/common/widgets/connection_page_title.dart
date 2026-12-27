import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../common.dart';
import 'malidesk_brand.dart';

Widget getConnectionPageTitle(BuildContext context, bool isWeb) {
  return Row(
    children: [
      Expanded(
          child: Row(
        children: [
          const MaliIcon.glyph(Icons.desktop_windows_rounded, size: 26),
          const SizedBox(width: 10),
          Flexible(
            child: AutoSizeText(
              translate('Control Remote Desktop'),
              maxLines: 1,
              style: Theme.of(context).textTheme.titleLarge?.merge(
                    const TextStyle(
                        height: 1.3,
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        fontFamily: 'Vazirmatn'),
                  ),
            ),
          ),
          const SizedBox(width: 6),
          Tooltip(
            waitDuration: Duration(milliseconds: 300),
            message: translate(isWeb ? "web_id_input_tip" : "id_input_tip"),
            child: Icon(
              Icons.help_outline_outlined,
              size: 16,
              color: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.color
                  ?.withOpacity(0.5),
            ),
          ),
        ],
      )),
    ],
  );
}

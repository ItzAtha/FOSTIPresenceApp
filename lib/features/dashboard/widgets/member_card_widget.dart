import 'package:attendance_management/core/translations/locale_keys.g.dart';
import 'package:attendance_management/routes/app_router.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/app_constants.dart';
import '../../../shared/models/member_model.dart';

class MemberCardWidget extends StatefulWidget {
  final String _name;
  final String _nim;
  final Divisions _division;
  final void Function() _editButton;
  final void Function() _rescanButton;

  const MemberCardWidget({
    super.key,
    required this._name,
    required this._nim,
    required this._division,
    required this._editButton,
    required this._rescanButton,
  });

  @override
  State<MemberCardWidget> createState() => _MemberCardWidgetState();
}

class _MemberCardWidgetState extends State<MemberCardWidget> {
  bool showEditButton = false;
  double editButtonWidth = 0.0;
  static const double maxEditButtonWidth = 48.0;

  void handleRouteChange() {
    if (!mounted) return;

    final String currentRoute =
        AppRouter.router.routerDelegate.currentConfiguration.last.matchedLocation;

    if (currentRoute != AppRoutes.memberRoutePath) {
      setState(() {
        showEditButton = false;
        editButtonWidth = 0.0;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    AppRouter.router.routerDelegate.addListener(handleRouteChange);
  }

  @override
  void dispose() {
    AppRouter.router.routerDelegate.removeListener(handleRouteChange);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    print(widget._division);
    String generation =
        "${widget._nim.substring(4, 6)}/${((int.tryParse(widget._nim.substring(4, 6)) ?? 0) + 1).toString()}";

    return GestureDetector(
      onHorizontalDragUpdate: (details) {
        setState(() {
          final delta = details.delta.dx;

          if (delta < 0) {
            editButtonWidth = (editButtonWidth + (-delta)).clamp(0, maxEditButtonWidth);
          } else if (delta > 0) {
            editButtonWidth = (editButtonWidth - delta).clamp(0, maxEditButtonWidth);
          }
        });
      },
      onHorizontalDragEnd: (details) {
        setState(() {
          editButtonWidth = editButtonWidth > (maxEditButtonWidth / 2) ? maxEditButtonWidth : 0;
        });
      },
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 120.0),
          child: IntrinsicHeight(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSizes.p16),
                    child: Row(
                      children: <Widget>[
                        const FaIcon(FontAwesomeIcons.solidUser, size: 36.0),
                        const SizedBox(width: 16.0),
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(widget._name, style: Theme.of(context).textTheme.titleSmall),
                              Text(
                                LocaleKeys.member_page_card_label_nim.tr(
                                  context: context,
                                  namedArgs: {'nim': widget._nim},
                                ),
                                style: Theme.of(context).textTheme.labelMedium,
                              ),
                              Text(
                                LocaleKeys.member_page_card_label_division.tr(
                                  context: context,
                                  namedArgs: {'division': widget._division.name},
                                ),
                                overflow: TextOverflow.ellipsis,
                                maxLines: 1,
                                style: Theme.of(context).textTheme.labelMedium,
                              ),
                              Text(
                                LocaleKeys.member_page_card_label_generation.tr(
                                  context: context,
                                  namedArgs: {'generation': generation},
                                ),
                                style: Theme.of(context).textTheme.labelMedium,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: editButtonWidth,
                  color: Colors.transparent,
                  child: editButtonWidth > 0
                      ? Material(
                          color: Colors.transparent,
                          child: Column(
                            children: <Widget>[
                              Expanded(
                                child: InkWell(
                                  onTap: widget._editButton,
                                  child: Container(
                                    color: Colors.orange,
                                    child: const Center(
                                      child: Padding(
                                        padding: EdgeInsets.all(AppSizes.p8),
                                        child: FaIcon(
                                          FontAwesomeIcons.pen,
                                          color: Colors.white,
                                          size: 20.0,
                                        ),
                                      ),
                                    ),
                                  )
                                ),
                              ),
                              if (widget._division == Divisions.bphi) Expanded(
                                child: InkWell(
                                  onTap: widget._rescanButton,
                                  child: Container(
                                    color: Colors.green,
                                    child: const Center(
                                      child: Padding(
                                        padding: EdgeInsets.all(AppSizes.p8),
                                        child: FaIcon(
                                          FontAwesomeIcons.idCard,
                                          color: Colors.white,
                                          size: 20.0,
                                        ),
                                      ),
                                    ),
                                  )
                                ),
                              ),
                            ],
                          )
                        )
                      : null,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

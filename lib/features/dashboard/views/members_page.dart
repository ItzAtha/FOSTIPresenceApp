import 'dart:async';
import 'dart:convert';

import 'package:adaptive_theme/adaptive_theme.dart';
import 'package:attendance_management/core/app_constants.dart';
import 'package:attendance_management/features/dashboard/models/member_filter.dart';
import 'package:attendance_management/shared/models/member_model.dart';
import 'package:attendance_management/shared/service/ble_service.dart';
import 'package:attendance_management/shared/service/stream_listener.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:toastification/toastification.dart';

import '../../../core/translations/locale_keys.g.dart';
import '../../../core/utils/connectivity_utils.dart';
import '../../../shared/provider/members_notifier.dart';
import '../widgets/member_card_widget.dart';

class MemberPage extends ConsumerStatefulWidget {
  const MemberPage({super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _MemberPageState();
}

class _MemberPageState extends ConsumerState<MemberPage> {
  int currentPage = 1;
  String searchQuery = "";
  static const int maxMemberPerPage = 12;

  Divisions? selectedDivision;
  MemberFilterQuery? filterQuery;
  FilterIndexSelection selectedFilterIndex = const FilterIndexSelection();

  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final ScrollController scrollController = ScrollController();
  final TextEditingController memberNameController = TextEditingController();
  final TextEditingController memberNIMController = TextEditingController();
  final TextEditingController searchBarController = TextEditingController();

  Future<void> memberEditButton({
    required List<MemberModel> membersData,
    required MemberModel memberData,
  }) async {
    MemberModel member = memberData;

    if (!await ConnectivityUtils.checkConnection()) {
      if (!mounted) return;

      Toastification().show(
        title: Text(LocaleKeys.notification_internet_lost_title.tr(context: context)),
        description: Text(LocaleKeys.notification_internet_lost_description.tr(context: context)),
        type: ToastificationType.info,
        style: ToastificationStyle.flat,
        alignment: Alignment.bottomCenter,
        autoCloseDuration: const Duration(seconds: 2),
        animationDuration: const Duration(milliseconds: 500),
      );
      return;
    }

    memberNameController.text = member.name;
    memberNIMController.text = member.nim;
    setState(() => selectedDivision = member.division);

    if (!mounted) return;

    var memberEditDialog = StatefulBuilder(
      builder: (context, dialogSetState) {
        return AlertDialog(
          title: Text(
            LocaleKeys.member_page_edit_dialog_title.tr(context: context),
            textAlign: TextAlign.center,
          ),
          content: Form(
            key: formKey,
            canPop: false,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  const SizedBox(height: 8.0),
                  TextFormField(
                    controller: memberNameController,
                    contextMenuBuilder: buildContextMenu,
                    decoration: InputDecoration(
                      labelText: LocaleKeys.member_page_edit_dialog_name_field_title.tr(
                        context: context,
                      ),
                      hintText: "Andi Setya Budi",
                      prefixIcon: const Center(
                        widthFactor: 1.0,
                        child: FaIcon(FontAwesomeIcons.user, size: 24.0),
                      ),
                      border: const OutlineInputBorder(),
                      errorMaxLines: 2,
                    ),
                    keyboardType: TextInputType.name,
                    textInputAction: TextInputAction.next,
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    validator: (String? value) {
                      if (value.toString().isEmpty) {
                        return LocaleKeys.member_page_edit_dialog_name_field_required.tr(
                          context: context,
                        );
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16.0),
                  TextFormField(
                    controller: memberNIMController,
                    contextMenuBuilder: buildContextMenu,
                    decoration: InputDecoration(
                      isDense: true,
                      labelText: LocaleKeys.member_page_edit_dialog_nim_field_title.tr(
                        context: context,
                      ),
                      hintText: "L200250001",
                      prefixIcon: const Center(
                        widthFactor: 1.0,
                        child: FaIcon(FontAwesomeIcons.idCard, size: 24.0),
                      ),
                      border: const OutlineInputBorder(),
                      errorMaxLines: 2,
                    ),
                    keyboardType: TextInputType.name,
                    textInputAction: TextInputAction.next,
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    validator: (String? value) {
                      bool isValidFormat = RegExp(r'^[A-Z][0-9]+$').hasMatch(value ?? '');
                      bool isNIMExists = membersData.any(
                        (user) => user.nim == value && user.memberId != member.memberId,
                      );

                      if (value.toString().isEmpty) {
                        return LocaleKeys.member_page_edit_dialog_nim_field_required_empty.tr(
                          context: context,
                        );
                      } else if (isNIMExists) {
                        return LocaleKeys.member_page_edit_dialog_nim_field_required_exists.tr(
                          context: context,
                        );
                      } else if (!isValidFormat) {
                        return LocaleKeys.member_page_edit_dialog_nim_field_required_invalid.tr(
                          context: context,
                        );
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16.0),
                  DropdownButtonFormField<Divisions>(
                    initialValue: selectedDivision,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: LocaleKeys.member_page_edit_dialog_division_field_label.tr(
                        context: context,
                      ),
                      hintText: LocaleKeys.member_page_edit_dialog_division_field_hint.tr(
                        context: context,
                      ),
                      prefixIcon: const Center(
                        widthFactor: 1.0,
                        child: FaIcon(FontAwesomeIcons.sitemap, size: 24.0),
                      ),
                    ),
                    items: Divisions.values.map((item) {
                      return DropdownMenuItem<Divisions>(
                        value: item,
                        child: Text(item.aliases, overflow: TextOverflow.ellipsis),
                      );
                    }).toList(),
                    onChanged: (Divisions? value) {
                      if (value == selectedDivision) return;
                      setState(() => selectedDivision = value);
                    },
                    validator: (Divisions? value) {
                      if (value == null) {
                        return LocaleKeys.member_page_edit_dialog_division_field_required.tr(
                          context: context,
                        );
                      }
                      return null;
                    },
                  ),
                ],
              ),
            ),
          ),
          actions: <Widget>[
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => validateFormInput(member),
                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
                    child: Text(
                      LocaleKeys.dialog_button_update.tr(context: context),
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                ),
                const SizedBox(width: 24.0),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => context.pop(),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.dangerZone,
                      side: const BorderSide(color: AppColors.dangerZone),
                    ),
                    child: Text(LocaleKeys.dialog_button_cancel.tr(context: context)),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );

    showDialog(
      context: context,
      animationStyle: const AnimationStyle(
        curve: Curves.easeIn,
        reverseCurve: Curves.easeOut,
        duration: Duration(milliseconds: 300),
      ),
      builder: (BuildContext context) {
        return memberEditDialog;
      },
    );
  }

  Future<void> memberRescanCardButton({required MemberModel member}) async {
    // Implementation for rescan card button
    bool isIdCardDetected = false;
    BleService bleService = BleService();

    Widget loadingRescan() {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            ValueListenableBuilder(
              valueListenable: AdaptiveTheme.of(context).modeChangeNotifier,
              builder: (_, mode, child) {
                return CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(
                    mode == AdaptiveThemeMode.light
                        ? AppColors.secondary
                        : AppColors.secondary.withValues(alpha: 0.6),
                  ),
                );
              },
            ),
            const SizedBox(height: 16.0),
            Text("Loading new member Card Id....", style: Theme.of(context).textTheme.labelMedium),
          ],
        ),
      );
    }

    Widget noBTConnected() {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(LocaleKeys.alert_card_no_bluetooth_description_on_rescan_card.tr(context: context)),
          const SizedBox(height: 16.0),
          const Icon(Icons.bluetooth_disabled, size: 72.0),
        ],
      );
    }

    Widget btConnected() {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text("Tap old ID Card of ${member.name} to re-scan with a new ID Card."),
          const SizedBox(height: 32.0),
          !isIdCardDetected ? const FaIcon(FontAwesomeIcons.idCard, size: 72.0) : loadingRescan(),
        ],
      );
    }

    BluetoothDevice? device = bleService.connectedDevice;
    if (device != null) {
      bleService.sendBluetoothData(device, '3');
    }

    var rescanMemberCard = StatefulBuilder(
      builder: (context, dialogSetState) {
        return StreamListener(
          stream: bleService.dataStream,
          onData: (context, receivedData) {
            Map<String, dynamic> decodedData = {};
            Map<String, dynamic> data = {};

            if (kDebugMode) {
              debugPrint("Received data: $receivedData");
            }

            try {
              decodedData = jsonDecode(receivedData);
              data = decodedData['data'];
            } catch (_, trace) {
              if (kDebugMode) {
                debugPrintStack(
                  stackTrace: trace,
                  label: "Error decoding received data",
                  maxFrames: 5,
                );
              }
            }

            if (decodedData['status'] == "NEW_CARD_DETECTED") {
              dialogSetState(() => isIdCardDetected = true);

              if (device != null) {
                String encodeData = "";
                String newCardId = data['newCardId'];

                if (newCardId.trim() == member.cardId.trim()) {
                  Map<String, dynamic> jsonPayload = {
                    "status": "CARD_EQUALS",
                    "message": "Member old Card Id is same as new Card Id",
                  };

                  encodeData = jsonEncode(jsonPayload);

                  Toastification().show(
                    title: Text(LocaleKeys.notification_member_title_main.tr(context: context)),
                    description: Text(
                      LocaleKeys.notification_member_description_on_rescan_equals.tr(
                        context: context,
                        namedArgs: {'cardId': newCardId},
                      ),
                    ),
                    type: ToastificationType.warning,
                    style: ToastificationStyle.flat,
                    alignment: Alignment.bottomCenter,
                    autoCloseDuration: const Duration(seconds: 2),
                    animationDuration: const Duration(milliseconds: 500),
                  );
                  dialogSetState(() => isIdCardDetected = false);
                } else {
                  Map<String, dynamic> jsonPayload = {
                    "member_id": member.memberId,
                    "old_card_uid": member.cardId,
                  };

                  encodeData = jsonEncode(jsonPayload);
                }
                bleService.sendBluetoothData(device, encodeData);
              } else {
                Toastification().show(
                  title: Text(LocaleKeys.notification_bluetooth_title.tr(context: context)),
                  description: Text(
                    LocaleKeys.notification_bluetooth_description_no_device_connected.tr(
                      context: context,
                    ),
                  ),
                  type: ToastificationType.warning,
                  style: ToastificationStyle.flat,
                  alignment: Alignment.bottomCenter,
                  autoCloseDuration: const Duration(seconds: 2),
                  animationDuration: const Duration(milliseconds: 500),
                );
                print("No Bluetooth device connected. Cannot send data.");
                dialogSetState(() => isIdCardDetected = false);
              }
            } else if (decodedData['status'] == "TIMEOUT_NO_DATA") {
              Toastification().show(
                title: Text(LocaleKeys.notification_member_title_main.tr(context: context)),
                description: Text(
                  LocaleKeys.notification_member_description_on_timeout.tr(context: context),
                ),
                type: ToastificationType.error,
                style: ToastificationStyle.flat,
                alignment: Alignment.bottomCenter,
                autoCloseDuration: const Duration(seconds: 2),
                animationDuration: const Duration(milliseconds: 500),
              );
              dialogSetState(() => isIdCardDetected = false);
            } else {
              String oldCardUID = data['oldCardId'] ?? "";
              String newCardUID = data['newCardId'] ?? "";
              ToastificationType notificationType = ToastificationType.error;

              if (decodedData['status'] == "RESCAN_CARD_SUCCESS") {
                notificationType = ToastificationType.success;
                ref.invalidate(membersProvider);
              }

              if (device != null) {
                bleService.sendBluetoothData(device, 'Cancel');
              }

              dialogSetState(() => isIdCardDetected = false);
              context.pop();

              Toastification().show(
                title: Text(LocaleKeys.notification_member_title_main.tr(context: context)),
                description: Text(
                  (decodedData['message_locale'] as String).tr(
                    context: context,
                    namedArgs: {'oldCardId': oldCardUID, "newCardId": newCardUID},
                  ),
                ),
                type: notificationType,
                style: ToastificationStyle.flat,
                alignment: Alignment.bottomCenter,
                autoCloseDuration: const Duration(seconds: 2),
                animationDuration: const Duration(milliseconds: 500),
              );
            }
          },
          child: AlertDialog(
            title: const Center(child: Text("Re-Scan Member Card")),
            content: ValueListenableBuilder(
              valueListenable: bleService.activeConnectionState,
              builder: (context, state, child) {
                return state == BleConnectionState.connected ? btConnected() : noBTConnected();
              },
            ),
            actions: <Widget>[
              OutlinedButton(
                onPressed: () {
                  if (device != null) {
                    bleService.sendBluetoothData(device, 'Cancel');
                  }
                  context.pop();
                },
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.dangerZone,
                  side: const BorderSide(color: AppColors.dangerZone),
                ),
                child: Text(LocaleKeys.dialog_button_cancel.tr(context: context)),
              ),
            ],
          ),
        );
      },
    );

    showDialog(
      context: context,
      barrierDismissible: false,
      animationStyle: const AnimationStyle(
        curve: Curves.easeIn,
        reverseCurve: Curves.easeOut,
        duration: Duration(milliseconds: 300),
      ),
      builder: (BuildContext context) {
        return rescanMemberCard;
      },
    );
  }

  Future<void> validateFormInput(MemberModel memberData) async {
    FormState? form = formKey.currentState;

    if (form != null) {
      if (form.validate()) {
        if (!await ConnectivityUtils.checkConnection()) {
          if (!mounted) return;

          Toastification().show(
            title: Text(LocaleKeys.notification_internet_lost_title.tr(context: context)),
            description: Text(
              LocaleKeys.notification_internet_lost_description.tr(context: context),
            ),
            type: ToastificationType.info,
            style: ToastificationStyle.flat,
            alignment: Alignment.bottomCenter,
            autoCloseDuration: const Duration(seconds: 2),
            animationDuration: const Duration(milliseconds: 500),
          );
          return;
        }

        if (!mounted) return;
        final updatedMember = memberData.copyWith(
          name: memberNameController.text,
          nim: memberNIMController.text,
          division: selectedDivision!,
        );

        bool isSuccess = await ref.read(membersProvider.notifier).updateMember(updatedMember);

        if (!mounted) return;

        if (isSuccess) {
          Toastification().show(
            title: Text(LocaleKeys.notification_member_title_main.tr(context: context)),
            description: Text(
              LocaleKeys.notification_member_description_on_update_success.tr(context: context),
            ),
            type: ToastificationType.success,
            style: ToastificationStyle.flat,
            alignment: Alignment.bottomCenter,
            autoCloseDuration: const Duration(seconds: 2),
            animationDuration: const Duration(milliseconds: 500),
          );
        } else {
          Toastification().show(
            title: Text(LocaleKeys.notification_member_title_main.tr(context: context)),
            description: Text(
              LocaleKeys.notification_member_description_on_update_failed.tr(context: context),
            ),
            type: ToastificationType.error,
            style: ToastificationStyle.flat,
            alignment: Alignment.bottomCenter,
            autoCloseDuration: const Duration(seconds: 2),
            animationDuration: const Duration(milliseconds: 500),
          );
        }
        context.pop();
      }
    }
  }

  Widget loadingData() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          ValueListenableBuilder(
            valueListenable: AdaptiveTheme.of(context).modeChangeNotifier,
            builder: (_, mode, child) {
              return CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(
                  mode == AdaptiveThemeMode.light
                      ? AppColors.secondary
                      : AppColors.secondary.withValues(alpha: 0.6),
                ),
              );
            },
          ),
          const SizedBox(height: 16.0),
          Text(
            LocaleKeys.member_page_data_state_loading.tr(context: context),
            style: Theme.of(context).textTheme.labelMedium,
          ),
        ],
      ),
    );
  }

  Widget noMembers() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Container(
            margin: const EdgeInsets.all(AppSizes.p16),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSizes.p16),
                child: Column(
                  children: <Widget>[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        const FaIcon(FontAwesomeIcons.userGroup, size: 32.0),
                        const SizedBox(width: 16.0),
                        Expanded(
                          child: Text(
                            LocaleKeys.member_page_data_state_no_data_title.tr(context: context),
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8.0),
                    const Divider(thickness: 1.5),
                    const SizedBox(height: 8.0),
                    Text(
                      LocaleKeys.member_page_data_state_no_data_description.tr(context: context),
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.labelMedium,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget noFilteredMember() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSizes.p16),
              child: Column(
                children: <Widget>[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      const FaIcon(FontAwesomeIcons.solidUser, size: 32.0),
                      const SizedBox(width: 16.0),
                      Expanded(
                        child: Text(
                          LocaleKeys.member_page_filter_not_found_title.tr(context: context),
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8.0),
                  const Divider(thickness: 1.5),
                  const SizedBox(height: 8.0),
                  Text(
                    LocaleKeys.member_page_filter_not_found_description.tr(context: context),
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.labelMedium,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget hasMembers(List<MemberModel> members) {
    List<MemberModel> filteredMembers = [];

    filteredMembers = members.where((member) {
      return member.name.toLowerCase().contains(searchQuery.toLowerCase());
    }).toList();

    if (filterQuery != null) {
      filteredMembers = filteredMembers.where((member) {
        final String memberGeneration = member.nim.substring(4, 6);

        final bool isDivisionMatch =
            filterQuery!.divisionName == null ||
            member.division.name.toLowerCase() == filterQuery!.divisionName!.toLowerCase();

        final bool isGenerationMatch =
            filterQuery!.generationName == null || memberGeneration == filterQuery!.generationName!;

        return isDivisionMatch && isGenerationMatch;
      }).toList();
    }

    final totalPages = (filteredMembers.length / maxMemberPerPage).ceil();
    if (totalPages > 0 && currentPage > totalPages) {
      currentPage = totalPages;
    }

    final startIndex = (currentPage - 1) * maxMemberPerPage;
    final endIndex = (startIndex + maxMemberPerPage).clamp(0, filteredMembers.length);
    final currentMembers = filteredMembers.sublist(startIndex, endIndex);

    return Column(
      children: <Widget>[
        Container(
          height: 50.0,
          margin: const EdgeInsets.all(AppSizes.p16),
          child: Row(
            children: <Widget>[
              Expanded(
                child: SearchBar(
                  controller: searchBarController,
                  contextMenuBuilder: buildContextMenu,
                  leading: const Icon(Icons.search),
                  trailing: <Widget>[
                    if (searchQuery.isNotEmpty)
                      IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          searchBarController.clear();
                          setState(() => searchQuery = "");
                        },
                      ),
                  ],
                  hintText: LocaleKeys.search_bar_member.tr(context: context),
                  textInputAction: TextInputAction.search,
                  onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
                  onChanged: (String value) {
                    setState(() {
                      searchQuery = value;
                      currentPage = 1;
                    });
                  },
                ),
              ),
              const SizedBox(width: 8.0),
              SizedBox(
                width: 45.0,
                height: 45.0,
                child: Material(
                  elevation: Theme.of(context).iconButtonTheme.style?.elevation?.resolve({}) ?? 4.0,
                  shape: Theme.of(context).iconButtonTheme.style?.shape?.resolve({}),
                  child: IconButton(
                    onPressed: () {
                      showModalBottomSheet(
                        context: context,
                        useRootNavigator: true,
                        builder: (context) {
                          return FilterSelectorMenu(
                            filterData: selectedFilterIndex,
                            filterDataName: filterQuery,
                            onFilterSelected: (query) => setState(() => filterQuery = query),
                            onFilterChange: (updatedFilter) => selectedFilterIndex = updatedFilter,
                          );
                        },
                      );
                    },
                    icon: const Icon(Icons.filter_list, size: 20.0),
                  ),
                ),
              ),
            ],
          ),
        ),

        Expanded(
          child: LayoutBuilder(
            builder: (context, constraint) {
              return SingleChildScrollView(
                controller: scrollController,
                padding: const EdgeInsets.all(AppSizes.p16),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraint.maxHeight - (AppSizes.p16 * 2)),
                  child: IntrinsicHeight(
                    child: Column(
                      children: <Widget>[
                        if (currentMembers.isEmpty) ...[
                          const Spacer(),
                          noFilteredMember(),
                        ] else
                          AnimationLimiter(
                            child: Column(
                              children: List<Widget>.generate(currentMembers.length, (index) {
                                final memberData = currentMembers[index];

                                return Column(
                                  children: <Widget>[
                                    AnimationConfiguration.staggeredList(
                                      position: index,
                                      delay: const Duration(milliseconds: 300),
                                      duration: const Duration(milliseconds: 800),
                                      child: SlideAnimation(
                                        verticalOffset: 50.0,
                                        child: FadeInAnimation(
                                          child: MemberCardWidget(
                                            key: ValueKey(memberData.memberId),
                                            name: memberData.name,
                                            nim: memberData.nim,
                                            division: memberData.division,
                                            editButton: () => memberEditButton(
                                              membersData: members,
                                              memberData: memberData,
                                            ),
                                            rescanButton: () =>
                                                memberRescanCardButton(member: memberData),
                                          ),
                                        ),
                                      ),
                                    ),

                                    if (index < currentMembers.length - 1)
                                      const SizedBox(height: 16.0),
                                  ],
                                );
                              }),
                            ),
                          ),
                        const SizedBox(height: 16.0),
                        const Spacer(),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: <Widget>[
                            previousPageButton(),
                            const SizedBox(width: 20.0),
                            Text(
                              LocaleKeys.paginating_page_info.tr(
                                context: context,
                                namedArgs: {'current': '$currentPage', 'total': '$totalPages'},
                              ),
                            ),
                            const SizedBox(width: 20.0),
                            nextPageButton(totalPages: totalPages),
                          ],
                        ),
                        SizedBox(height: MediaQuery.of(context).padding.bottom),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget previousPageButton() {
    return IconButton(
      icon: const Icon(Icons.arrow_back_ios),
      color: Colors.white,
      style: IconButton.styleFrom(
        minimumSize: const Size(50, 40),
        backgroundColor: currentPage > 1 ? AppColors.primary : Colors.grey,
      ),
      onPressed: currentPage > 1
          ? () {
              setState(() {
                currentPage--;
              });

              scrollController.animateTo(
                0.0,
                duration: const Duration(milliseconds: 500),
                curve: Curves.easeInOut,
              );
            }
          : null,
    );
  }

  Widget nextPageButton({required int totalPages}) {
    return IconButton(
      icon: const Icon(Icons.arrow_forward_ios),
      color: Colors.white,
      style: IconButton.styleFrom(
        minimumSize: const Size(50, 40),
        backgroundColor: currentPage < totalPages ? AppColors.primary : Colors.grey,
      ),
      onPressed: currentPage < totalPages
          ? () {
              setState(() {
                currentPage++;
              });

              scrollController.animateTo(
                0.0,
                duration: const Duration(milliseconds: 500),
                curve: Curves.easeInOut,
              );
            }
          : null,
    );
  }

  Widget buildContextMenu(BuildContext context, EditableTextState editableTextState) {
    return IconButtonTheme(
      data: const IconButtonThemeData(),
      child: AdaptiveTextSelectionToolbar.editableText(editableTextState: editableTextState),
    );
  }

  @override
  void dispose() {
    scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final membersAsync = ref.watch(membersProvider);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: membersAsync.when(
          loading: () => loadingData(),
          error: (error, stackTrace) => noMembers(),
          data: (members) {
            if (members.isEmpty) {
              return noMembers();
            }

            return hasMembers(members);
          },
        ),
      ),
    );
  }
}

enum MemberFilterType { division, generation }

class FilterSelectorMenu extends StatefulWidget {
  const FilterSelectorMenu({
    super.key,
    required this._filterData,
    required this._filterDataName,
    required this._onFilterSelected,
    required this._onFilterChange,
  });

  final FilterIndexSelection _filterData;
  final MemberFilterQuery? _filterDataName;

  final ValueChanged<MemberFilterQuery?> _onFilterSelected;
  final ValueChanged<FilterIndexSelection> _onFilterChange;

  @override
  State<StatefulWidget> createState() => _FilterSelectorMenuState();
}

class _FilterSelectorMenuState extends State<FilterSelectorMenu> {
  final List<Divisions> divisions = [
    Divisions.ristek,
    Divisions.keor,
    Divisions.hubpub,
    Divisions.bphi,
  ];
  final List<int> generation = [];

  late FilterIndexSelection filterSelectionData;
  late MemberFilterQuery filteredSelectionName;

  @override
  void initState() {
    super.initState();
    filterSelectionData = widget._filterData;
    filteredSelectionName = widget._filterDataName ?? const MemberFilterQuery();

    int currentYear = DateTime.now().year;
    generation.addAll(List.generate(4, (index) => currentYear - 3 + index));
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.only(
          left: AppSizes.p16,
          right: AppSizes.p16,
          bottom: AppSizes.p24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              LocaleKeys.member_page_filter_title.tr(context: context),
              style: Theme.of(context).textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16.0),
            Text(
              LocaleKeys.member_page_filter_by_division.tr(context: context),
              style: Theme.of(context).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600),
            ),
            const Divider(thickness: 0.8, height: 10.0),
            const SizedBox(height: 8.0),
            Wrap(
              spacing: 8.0,
              alignment: WrapAlignment.spaceEvenly,
              children: List<Widget>.generate(divisions.length, (index) {
                return FilterChip(
                  label: Text(
                    divisions[index].aliases,
                    style: Theme.of(context).textTheme.labelMedium,
                  ),
                  onSelected: (selected) {
                    setState(() {
                      filterSelectionData = filterSelectionData.copyWith(
                        divisionIndex: selected ? index : null,
                      );

                      filteredSelectionName = MemberFilterQuery(
                        divisionName: selected ? divisions[index].name : null,
                        generationName: filteredSelectionName.generationName,
                      );
                    });

                    widget._onFilterChange(filterSelectionData);
                  },
                  selected: filterSelectionData.divisionIndex != null
                      ? filterSelectionData.divisionIndex == index
                      : false,
                );
              }),
            ),
            const SizedBox(height: 16.0),
            Text(
              LocaleKeys.member_page_filter_by_generation.tr(context: context),
              style: Theme.of(context).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600),
            ),
            const Divider(thickness: 0.8, height: 10.0),
            const SizedBox(height: 8.0),
            Wrap(
              spacing: 8.0,
              alignment: WrapAlignment.spaceEvenly,
              children: List<Widget>.generate(generation.length, (index) {
                return FilterChip(
                  label: Text(
                    generation[index].toString(),
                    style: Theme.of(context).textTheme.labelMedium,
                  ),
                  onSelected: (selected) {
                    setState(() {
                      filterSelectionData = filterSelectionData.copyWith(
                        generationIndex: selected ? index : null,
                      );

                      filteredSelectionName = MemberFilterQuery(
                        divisionName: filteredSelectionName.divisionName,
                        generationName: selected ? generation[index].toString().substring(2) : null,
                      );
                    });

                    widget._onFilterChange(filterSelectionData);
                  },
                  selected: filterSelectionData.generationIndex != null
                      ? filterSelectionData.generationIndex == index
                      : false,
                );
              }),
            ),
            const SizedBox(height: 32.0),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: <Widget>[
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      setState(() {
                        filterSelectionData = const FilterIndexSelection();
                      });
                      widget._onFilterSelected(null);
                      widget._onFilterChange(filterSelectionData);
                      Navigator.pop(context);
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.grey,
                      padding: const EdgeInsets.symmetric(vertical: AppSizes.p12),
                      side: BorderSide(color: Colors.grey.shade600),
                    ),
                    child: Text(
                      LocaleKeys.filter_clear.tr(context: context),
                      style: Theme.of(context).textTheme.labelLarge,
                    ),
                  ),
                ),
                const SizedBox(width: 15.0),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      widget._onFilterSelected(filteredSelectionName);
                      Navigator.pop(context);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      padding: const EdgeInsets.symmetric(vertical: AppSizes.p12),
                    ),
                    child: Text(
                      LocaleKeys.filter_apply.tr(context: context),
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

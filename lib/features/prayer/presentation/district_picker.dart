import 'package:flutter/material.dart';

import 'package:alokpath/features/prayer/domain/district.dart';
import 'package:alokpath/l10n/app_strings.dart';
import 'package:alokpath/l10n/area_strings.dart';

/// নিচ থেকে ওঠা পাতায় ৬৪ জেলার মধ্যে খুঁজে এলাকা বাছাই করায়। না বাছলে null।
Future<District?> showDistrictPicker(BuildContext context, District current) {
  return showModalBottomSheet<District>(
    context: context,
    isScrollControlled: true,
    builder: (BuildContext sheetContext) => _DistrictSheet(current: current),
  );
}

class _DistrictSheet extends StatefulWidget {
  const _DistrictSheet({required this.current});

  final District current;

  @override
  State<_DistrictSheet> createState() => _DistrictSheetState();
}

class _DistrictSheetState extends State<_DistrictSheet> {
  String _query = '';

  List<District> _matches() {
    final String q = _query.trim();
    if (q.isEmpty) return kDistricts;
    return kDistricts.where((District d) => d.nameBn.contains(q)).toList();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final MediaQueryData mq = MediaQuery.of(context);
    final double available = mq.size.height - mq.viewInsets.bottom;
    final List<District> items = _matches();
    final bool searching = _query.trim().isNotEmpty;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(bottom: mq.viewInsets.bottom),
        child: SizedBox(
          height: available * 0.7,
          child: Column(
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(AppStrings.chooseArea, style: theme.textTheme.titleMedium),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: TextField(
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.search),
                    hintText: AreaStrings.searchHint,
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                  onChanged: (String value) => setState(() => _query = value),
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: items.isEmpty
                    ? Center(child: Text(AreaStrings.noResult, style: theme.textTheme.bodyMedium))
                    : ListView.builder(
                        itemCount: items.length,
                        itemBuilder: (BuildContext context, int i) {
                          final District d = items[i];
                          final Widget tile = ListTile(
                            title: Text(d.nameBn),
                            trailing: d.id == widget.current.id ? const Icon(Icons.check) : null,
                            onTap: () => Navigator.of(context).pop(d),
                          );
                          // বিভাগীয় শহরের পরে একটি দাগ, খোঁজার সময় নয়।
                          if (!searching && i == kMainDistrictCount - 1) {
                            return Column(children: <Widget>[tile, const Divider(height: 1)]);
                          }
                          return tile;
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}